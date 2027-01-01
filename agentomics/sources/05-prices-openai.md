# OpenAI API prices

*Prices fetched 2026-12-22 from platform.openai.com/docs/pricing.*

Label: claimed (vendor list price, fetched live this run). Prices per 1M tokens unless noted.
As-of: 2026-12-22. Tier semantics: "Short" = requests with up to 272,000 input tokens
(incl. cached); above that, "Long" rates apply to ALL input+output tokens in the request.

## Standard tier (text tokens, per 1M)

| Model | Short in | Short out | Short cached in | Short 30m write | Short 12h write | Long in | Long out | Long cached in |
|---|---|---|---|---|---|---|---|---|
| gpt-6.3-astra | 8.00 | 40.00 | 0.40 | 10.00 | 20.00 | 16.00 | 60.00 | 0.80 |
| gpt-6.2-astra | 8.00 | 40.00 | 0.40 | 10.00 | 20.00 | 16.00 | 60.00 | 0.80 |
| gpt-6-astra | 10.00 | 50.00 | 1.00 | 12.50 | 25.00 | 20.00 | 75.00 | 2.00 |
| gpt-6.2-sol | 2.00 | 10.00 | 0.10 | 2.50 | 5.00 | 4.00 | 15.00 | 0.20 |
| gpt-6.1-sol | 2.00 | 10.00 | 0.10 | 2.50 | 5.00 | 4.00 | 15.00 | 0.20 |
| gpt-6-sol | 2.00 | 10.00 | 0.20 | 2.50 | 5.00 | 4.00 | 15.00 | 0.40 |
| gpt-6.1-terra | 1.00 | 5.00 | 0.05 | 1.25 | 2.50 | 2.00 | 7.50 | 0.10 |
| gpt-6-luna | 0.10 | 0.50 | 0.01 | 0.125 | 0.25 | 0.20 | 0.75 | 0.02 |
| gpt-5.6-sol | 5.00 | 30.00 | 0.50 | 6.25 | 12.50 | 10.00 | 45.00 | 1.00 |
| gpt-5.6-terra | 2.00 | 12.00 | 0.20 | 2.50 | 5.00 | 4.00 | 18.00 | 0.40 |
| gpt-5.6-luna | 0.20 | 1.20 | 0.02 | 0.25 | 0.50 | 0.40 | 1.80 | 0.04 |
| gpt-5.5 (<272K) | 5.00 | 30.00 | 0.50 | - | - | 10.00 | 45.00 | 1.00 |
| gpt-5.5-pro (<272K) | 30.00 | 180.00 | - | - | - | 60.00 | 270.00 | - |
| gpt-5.4 (<272K) | 2.50 | 15.00 | 0.25 | - | - | 5.00 | 22.50 | 0.50 |
| gpt-5.4-pro (<272K) | 30.00 | 180.00 | - | - | - | 60.00 | 270.00 | - |
| gpt-5.4-mini | 0.75 | 4.50 | 0.075 | - | - | - | - | - |
| gpt-5.4-nano | 0.20 | 1.25 | 0.02 | - | - | - | - | - |
| gpt-5.2 | 1.75 | 14.00 | 0.175 | - | - | - | - | - |
| gpt-5.2-pro | 21.00 | 168.00 | - | - | - | - | - | - |
| gpt-5.1 | 1.25 | 10.00 | 0.125 | - | - | - | - | - |
| gpt-4.1 | 2.00 | 8.00 | 0.50 | - | - | - | - | - |
| gpt-4.1-mini | 0.40 | 1.60 | 0.10 | - | - | - | - | - |
| gpt-4o | 2.50 | 10.00 | 1.25 | - | - | - | - | - |
| gpt-4o-mini | 0.15 | 0.60 | 0.075 | - | - | - | - | - |

## Derived tier multipliers (inferred from the tables above, same fetch)

- Fast mode ("priority processing", renamed 2026-07-30) = 2x Standard ( Astra/Sol/Terra/Luna rows confirm exactly 2x).
- Ultrafast = 3x Standard for gpt-6.2-astra/sol (promotional through 2027-02-28; from 2026-03-01 Ultrafast = 6x Standard for these two).
- Batch API = 0.5x Standard for GPT-6.x text models ( Astra 8->4, Sol 2->1, Terra 1->0.5, Luna 0.10->0.05).
- Flex processing = same as Batch for GPT-6.x text models; GPT-6.3 Astra/6.2 Astra/6.2 Sol do not support Flex.
- Background completion windows: 2-hour window = 0.7x Standard; 8-hour window = 0.6x Standard (GPT-6.3 Astra, 6.2 Astra, 6.2 Sol, 6.1 Terra, 6 Luna).
- Cached input = 0.05x Standard input (5%); 30m cache write = 1.25x input; 12h cache write = 2.5x input.
- Regional processing (data residency) +10% for models released on/after 2026-03-05; FedRAMP +10% (GPT-6.3 Astra total premium 10% when both apply).
- Private Inference (alpha) +40% over standard token rates (confidential computing).

## Tools / services (per unit)

- Web search: $10.00 / 1k calls + search content tokens at model rates (gpt-4o-mini & gpt-4.1-mini non-preview: fixed 8,000-token block per call).
- Containers (Hosted Shell / Code Interpreter): 1 GB $0.03, 4 GB $0.12, 16 GB $0.48, 64 GB $1.92 per 20-min session per container; minute billing, 5-min minimum.
- File search: storage $0.10/GB-day (1 GB free); tool call $2.50/1k calls (Responses API only).
- Agent Kit (ChatKit upload storage): $0.10/GB-day (1 GB free/account/month).
- Embeddings: text-embedding-3-small $0.02/1M; text-embedding-3-large $0.13/1M; ada-002 $0.10/1M.
- Moderation: omni-moderation-latest Free.
- Audio: gpt-live-1.2 $0.05/min active audio, $0.07/min audio+video, $0.02/min standby; transcription $0.0045-$0.006/min; gpt-realtime-2.1 audio in $32/out $64 per 1M (cached $0.40).
- Images: gpt-image-2.x image in $8.00, out $30.00, cached $2.00 per 1M (batch: 4/15/1).
- ChatGPT subscription plans: Free $0; Pro $17/mo annual ($20 monthly); Max $100/mo; Ultra $200/mo (fetched 2026-12-22; consumer plans, context window "up to 1M varies by model").

## Fine-tuning (per 1M; closed to new users from 2026-12-15)

- gpt-4.1: training $25, standard in $3/out $12/cached $0.75; batch in $1.50/out $6/cached $0.50.
- gpt-4.1-mini: training $5, in $0.80/out $3.20/cached $0.20; batch $0.40/$1.60/$0.10.
- gpt-4o: training $25, in $3.75/out $15/cached $1.875; batch $2.225/$12.50/$0.90.
- gpt-4o-mini: training $3, in $0.30/out $1.20/cached $0.15; batch $0.15/$0.60/$0.075.

## Notes

- Fine-tuning closed to new self-serve users 2026-12-15; fine-tuned models remain available until base-model shutdown.
- OpenAI models on Bedrock/Vertex/Azure billed through those services (links on the pricing page).