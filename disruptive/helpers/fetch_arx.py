#!/usr/bin/env python3
"""Batch-fetch arXiv search UI pages for the deep-dive wave (paced).
Writes /tmp/opencode/arx/<topic>.html per query group; extracts candidates.
"""
import os, subprocess, time, sys

OUT = "/tmp/opencode/arx"
os.makedirs(OUT, exist_ok=True)
UA = "Mozilla/5.0 (X11; Linux x86_64) researchagent-deepdive/1.0"

QUERIES = {
 "quantization": [
   'all:%22quantization%22+AND+all:%22large+language+models%22',
   'ti:%22FP8%22',
   'all:%22KV+cache%22+AND+all:quantization',
   'ti:GPTQ+OR+ti:AWQ+OR+ti:SmoothQuant',
   'all:microscaling+AND+all:formats',
   'all:%22quantization-aware+training%22',
   'all:%22weight-only+quantization%22',
   'all:%22FP4%22+AND+all:inference',
 ],
 "rl": [
   'all:%22reinforcement+learning+from+human+feedback%22',
   'ti:GRPO',
   'ti:%22direct+preference+optimization%22',
   'all:RLAIF',
   'ti:%22reward+model%22+AND+all:%22language+model%22',
   'all:%22verifiable+rewards%22',
   'all:%22reinforcement+learning%22+AND+all:%22reasoning%22+AND+all:survey',
 ],
 "kernels": [
   'all:%22Triton%22+AND+all:%22kernel+generation%22',
   'all:KernelBench',
   'all:%22GPU+kernel%22+AND+all:%22large+language+model%22',
   'all:%22auto-tuning%22+AND+all:%22GPU+kernel%22',
   'ti:%22Triton%22+AND+all:compiler',
   'all:%22Mojo%22+AND+all:GPU',
   'all:%22kernel+optimization%22+AND+all:agent',
 ],
 "worldmodels": [
   'ti:%22world+model%22+AND+all:video',
   'all:%22world+model%22+AND+all:robotics',
   'ti:Genie',
   'all:%22world+foundation+model%22',
   'all:%22sim2real%22+AND+all:%22robot%22',
   'ti:%22V-JEPA%22+OR+all:%22joint+embedding+predictive%22',
   'all:%22video+prediction%22+AND+all:%22world+model%22',
 ],
 "interp": [
   'all:%22sparse+autoencoder%22+AND+all:%22language+model%22',
   'all:%22mechanistic+interpretability%22+AND+all:survey',
   'all:%22circuit+analysis%22+AND+all:transformer',
   'all:%22probing+classifier%22',
   'all:%22sparse+autoencoders%22',
   'all:interpretability+AND+all:%22large+language+models%22+AND+all:survey',
 ],
 "sandbox": [
   'ti:jailbreak+AND+all:%22large+language+model%22',
   'all:%22prompt+injection%22',
   'all:%22sandbox+escape%22',
   'all:%22red+teaming%22+AND+all:%22large+language+model%22',
   'all:%22agent+security%22',
   'ti:%22prompt+injection%22',
 ],
 "ai4sec": [
   'all:%22fuzzing%22+AND+all:%22large+language+model%22',
   'all:%22vulnerability+discovery%22+AND+all:%22large+language+model%22',
   'all:%22patch+generation%22+AND+all:%22large+language+model%22',
   'all:%22capture+the+flag%22+AND+all:LLM',
   'all:%22binary+analysis%22+AND+all:%22large+language+model%22',
 ],
 "codesec": [
   'all:%22secure+code+generation%22',
   'all:%22AI-generated+code%22+AND+all:security',
   'all:%22static+analysis%22+AND+all:%22LLM-generated+code%22',
   'all:%22supply+chain%22+AND+all:%22code+generation%22+AND+all:security',
   'all:%22insecure+code%22+AND+all:%22large+language+model%22',
 ],
 "formal": [
   'all:%22formal+verification%22+AND+all:%22neural+networks%22+AND+all:survey',
   'all:%22theorem+proving%22+AND+all:%22large+language+model%22',
   'all:%22Lean%22+AND+all:%22proof+assistant%22',
   'all:%22TLA%2B%22',
   'all:%22verified%22+AND+all:%22transformer%22+AND+all:%22formal%22',
   'all:%22formal+methods%22+AND+all:%22AI+systems%22',
 ],
}

def fetch(query, path):
    url = f"https://arxiv.org/search/?query={query}&searchtype=all&start=0"
    for attempt in range(3):
        r = subprocess.run(["curl", "-s", "--max-time", "45", "-A", UA, url, "-o", path],
                           capture_output=True)
        if os.path.getsize(path) > 20000:
            return True
        time.sleep(10 * (attempt + 1))
    return False

topics = sys.argv[1:] or list(QUERIES)
for topic in topics:
    qs = QUERIES[topic]
    for i, q in enumerate(qs):
        path = f"{OUT}/{topic}_{i}.html"
        ok = fetch(q, path)
        n = 0
        if ok:
            n = open(path, encoding="utf-8", errors="ignore").read().count('class="arxiv-result"')
        print(f"{topic} [{i}] {'OK' if ok else 'FAIL'} results~{n} :: {q[:70]}", flush=True)
        time.sleep(5)
print("DONE", flush=True)
