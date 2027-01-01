#!/usr/bin/env python3
"""Token ledger for researchagent.

Computes token-usage totals from two sources:

1. MEASURED: OpenCode session database on this machine
   (~/.local/share/opencode/opencode.db, table session_v2). This counts every
   session started from this machine's OpenCode — including the local Qwen4
   sessions served by LM Studio (provider lmstudio-nimo).
2. ESTIMATED: container goal-mode runs (researchagent-podman.sh). Those run
   the agent inside a podman container with its own HOME, so their usage is
   NOT in the host database. We estimate them from the number of directive
   waves recorded in PROGRESS.md ("goal mode (max 5 attempts)" entries) times
   documented per-attempt assumptions (overridable on the CLI).

Categories tracked (user request 2026-12-17):
- input tokens (measured + container estimate)
- output / writing tokens
- thinking / reasoning tokens
- error-correction tokens (proxy: tokens of sessions that ended failed or
  interrupted — i.e. work spent retrying/fixing; reported as its own category,
  a subset of the measured input/output/thinking totals, not added on top)

Also computes:
- a hypothetical cost if the same token volume had been bought at popular API
  prices (Claude-sonnet-class, GPT-4o-class, Gemini-flash-class);
- the ACTUAL cost: electricity only, since everything ran on local Qwen4 via
  LM Studio. Estimated from session busy-time x an assumed system power draw
  x an assumed electricity rate.

Writes token_ledger.json and refreshes the README section between the
<!-- TOKEN_LEDGER_START --> / <!-- TOKEN_LEDGER_END --> markers. Re-run this
script after any research wave to keep the totals current.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sqlite3
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DB = Path.home() / ".local/share/opencode/opencode.db"
LEDGER = ROOT / "token_ledger.json"
README = ROOT / "README.md"
PROGRESS = ROOT / "PROGRESS.md"

# Popular-API price points, USD per 1M tokens (list prices). Grounded in dated fetches
# (recorded again in token_ledger.json "pricing_sources"). Refreshed 2027-01-01:
# - Claude Sonnet-class: Sonnet 5.6 = Sonnet 5.5 pricing, $2 in / $10 out, cache read
#   $0.10 (0.05x base) — platform.claude.com/docs/en/about-claude/pricing, fetched
#   2027-01-01 (Sonnet 5.6 released 2026-12-21 at the identical $2/$10 rate).
# - GPT-6.2-Sol-class: $2 in / $10 out, cached input $0.10 (short tier, <=272K) —
#   developers.openai.com/api/docs/pricing, fetched 2027-01-01. Replaces the previous
#   gpt-4o tier ($2.50/$10/$1.25, fetched 2026-12-22): gpt-4o retires from the API on
#   2027-01-14, and gpt-6.2-sol is the live model in the same price band.
# - Gemini Flash-class: Gemini 3.8 Flash $1.50 in / $7.50 out, cache read $0.15 —
#   aistudio.google.com/docs/pricing + cloud.google.com/model-garden/pricing, fetched
#   2027-01-01. The introductory $0.75/$3.75 rate expired 2026-12-31; standard pricing
#   applies from 2027-01-01.
API_PRICES = {
    "Claude Sonnet-class (Sonnet 5.5/5.6 $2/$10 per M; fetched 2027-01-01)":
        {"in": 2.0, "out": 10.0, "cache": 0.10},
    "GPT-6.2-Sol-class ($2/$10 per M; fetched 2027-01-01; replaces gpt-4o, retires 2027-01-14)":
        {"in": 2.0, "out": 10.0, "cache": 0.10},
    "Gemini Flash-class (3.8 Flash $1.50/$7.50 per M from 2027-01-01; fetched 2027-01-01)":
        {"in": 1.5, "out": 7.5, "cache": 0.15},
}

PRICING_SOURCES = {
    "Claude Sonnet-class": "platform.claude.com/docs/en/about-claude/pricing, fetched 2027-01-01 "
                           "(Sonnet 5.6 = Sonnet 5.5 rate: $2 in / $10 out / $0.10 cache read per M)",
    "GPT-6.2-Sol-class": "developers.openai.com/api/docs/pricing, fetched 2027-01-01 "
                         "(gpt-6.2-sol short tier: $2 in / $10 out / $0.10 cached per M; replaces the "
                         "gpt-4o tier $2.50/$10/$1.25 fetched 2026-12-22, gpt-4o API shutdown 2027-01-14)",
    "Gemini Flash-class": "aistudio.google.com/docs/pricing + cloud.google.com/model-garden/pricing, "
                          "fetched 2027-01-01 (Gemini 3.8 Flash standard: $1.50 in / $7.50 out / $0.15 "
                          "cache per M; introductory $0.75/$3.75 expired 2026-12-31)",
}


def measured() -> dict:
    con = sqlite3.connect(f"file:{DB}?mode=ro", uri=True)
    cur = con.cursor()
    rows = list(cur.execute(
        "select idle_outcome, tokens_input, tokens_output, tokens_reasoning,"
        " tokens_cache_read, tokens_cache_write, time_busy from session_v2"
        " where directory like '/mnt/f/researchagent%' or directory = '/content'"))
    con.close()
    tot = {"input": 0, "output": 0, "reasoning": 0, "cache_read": 0,
           "cache_write": 0, "busy_ns": 0, "sessions": len(rows)}
    err = {"input": 0, "output": 0, "reasoning": 0}
    for outcome, ti, to, tr, tcr, tcw, busy in rows:
        tot["input"] += ti or 0
        tot["output"] += to or 0
        tot["reasoning"] += tr or 0
        tot["cache_read"] += tcr or 0
        tot["cache_write"] += tcw or 0
        tot["busy_ns"] += busy or 0
        if outcome in ("failed", "interrupted"):
            err["input"] += ti or 0
            err["output"] += to or 0
            err["reasoning"] += tr or 0
    return {"total": tot, "error_correction": err}


def container_estimate(waves: int, attempts_per_wave: float,
                      in_per_attempt: int, out_per_attempt: int,
                      think_per_attempt: int) -> dict:
    attempts = waves * attempts_per_wave
    return {"waves": waves, "attempts": attempts,
            "input": int(attempts * in_per_attempt),
            "output": int(attempts * out_per_attempt),
            "reasoning": int(attempts * think_per_attempt),
            "assumptions": {
                "attempts_per_wave": attempts_per_wave,
                "input_tokens_per_attempt": in_per_attempt,
                "output_tokens_per_attempt": out_per_attempt,
                "thinking_tokens_per_attempt": think_per_attempt,
                "note": ("container goal-mode runs bypass the host OpenCode "
                         "database; per-attempt volumes are documented "
                         "assumptions (context re-send + context-guard strikes)"),
            },
        }


def fmt(n: float) -> str:
    return f"{n:,.0f}"


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--waves", type=int, default=None,
                    help="container directive waves (default: counted from PROGRESS.md)")
    ap.add_argument("--attempts-per-wave", type=float, default=3.0)
    ap.add_argument("--in-per-attempt", type=int, default=2_500_000)
    ap.add_argument("--out-per-attempt", type=int, default=30_000)
    ap.add_argument("--think-per-attempt", type=int, default=25_000)
    ap.add_argument("--kw", type=float, default=0.25,
                    help="assumed average system power draw during inference")
    ap.add_argument("--kwh-price", type=float, default=0.15,
                    help="assumed electricity price, USD per kWh")
    args = ap.parse_args()

    waves = args.waves
    if waves is None:
        waves = len(re.findall(r"goal mode \(max 5 attempts\)",
                               PROGRESS.read_text(encoding="utf-8")))
    m = measured()
    cont = container_estimate(waves, args.attempts_per_wave, args.in_per_attempt,
                              args.out_per_attempt, args.think_per_attempt)
    t = m["total"]
    e = m["error_correction"]

    input_total = t["input"] + cont["input"]
    output_total = t["output"] + cont["output"]
    think_total = t["reasoning"] + cont["reasoning"]

    hours = t["busy_ns"] / 1e9 / 3600.0
    kwh = hours * args.kw
    elec_cost = kwh * args.kwh_price

    api_costs = {}
    for name, p in API_PRICES.items():
        api_costs[name] = round(
            input_total / 1e6 * p["in"] + output_total / 1e6 * p["out"]
            + t["cache_read"] / 1e6 * p["cache"], 2)
    _api_vals = list(api_costs.values())
    api_min, api_max = min(_api_vals), max(_api_vals)
    api_summary = "; ".join(f"{k.split(' (')[0]} ${v:,.0f}" for k, v in api_costs.items())

    ledger = {
        "generated": date.today().isoformat(),
        "sources": {
            "measured": "opencode.db session_v2, directories /mnt/f/researchagent* and /content (includes local Qwen4 sessions run via OpenCode)",
            "container_runs_estimate": cont["assumptions"],
            "api_price_points": PRICING_SOURCES,
        },
        "measured": {"sessions": t["sessions"], **t},
        "error_correction_proxy": e,
        "container_runs_estimate": cont,
        "totals": {
            "input": input_total,
            "output_writing": output_total,
            "thinking": think_total,
            "cache_read": t["cache_read"],
            "cache_write": t["cache_write"],
            "error_correction_proxy_input": e["input"],
            "error_correction_proxy_output": e["output"],
            "error_correction_proxy_thinking": e["reasoning"],
        },
        "cost": {
            "actual": f"electricity only (local Qwen4 via LM Studio): ~{hours:.0f} h busy x {args.kw} kW x ${args.kwh_price}/kWh = ~${elec_cost:.2f}",
            "busy_hours_estimate": round(hours, 1),
            "electricity_usd_estimate": round(elec_cost, 2),
            "hypothetical_api_prices_usd": api_costs,
            "note": ("everything was built with local AI (Qwen4), so the real "
                     "spend is electricity only; the API figures are what the "
                     "same token volume would cost at popular list prices"),
        },
    }
    LEDGER.write_text(json.dumps(ledger, indent=2) + "\n", encoding="utf-8")

    # ---- README section between markers ----
    section = f"""<!-- TOKEN_LEDGER_START -->
## Token usage & cost (estimates)

Total token usage across the researchagent waves (kept current by
`python3 update_token_ledger.py`; details in [token_ledger.json](token_ledger.json)):

| Category | Tokens |
| --- | ---: |
| Input (context sent to the model) | {fmt(input_total)} |
| Output / writing | {fmt(output_total)} |
| Thinking / reasoning | {fmt(think_total)} |
| Error-correction work (proxy: failed/interrupted sessions) | {fmt(e["input"])} in / {fmt(e["output"])} out / {fmt(e["reasoning"])} think |
| Cache reads (prompt cache) | {fmt(t["cache_read"])} |

Most of the work ran on **local Qwen4 via LM Studio**, so the real cost was
**electricity only** (~{hours:.0f} h of busy time ≈ ~{kwh:.0f} kWh ≈ ~${elec_cost:.2f}).
Had the same token volume been bought at popular API list prices it would have
cost roughly ${api_min:,.0f}–${api_max:,.0f} across the three class price points
({api_summary}); each class price point carries its source and fetch date in
`token_ledger.json` (sources.api_price_points). Container goal-mode runs are not
recorded in the host OpenCode database, so they are included as a documented
estimate ({cont["waves"]} waves × {args.attempts_per_wave:g} attempts ×
{fmt(args.in_per_attempt)} input tokens/attempt).
<!-- TOKEN_LEDGER_END -->"""

    text = README.read_text(encoding="utf-8")
    if "<!-- TOKEN_LEDGER_START -->" in text:
        text = re.sub(r"<!-- TOKEN_LEDGER_START -->.*?<!-- TOKEN_LEDGER_END -->",
                      section, text, flags=re.S)
    else:
        text = text.rstrip("\n") + "\n\n" + section + "\n"
    README.write_text(text, encoding="utf-8")

    print(f"ledger written: {LEDGER}")
    print(f"  input={fmt(input_total)} output={fmt(output_total)} "
          f"thinking={fmt(think_total)} cache_read={fmt(t['cache_read'])}")
    print(f"  error-correction proxy: {fmt(e['input'])} in / {fmt(e['output'])} out / {fmt(e['reasoning'])} think")
    print(f"  actual cost (electricity): ~${elec_cost:.2f}; API-equivalent: "
          + ", ".join(f"${v:,.0f}" for v in api_costs.values()))


if __name__ == "__main__":
    main()