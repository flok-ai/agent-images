# Vercel AI Gateway Model Configuration

This image uses [Vercel's AI Gateway](https://vercel.com/ai-gateway) as a centralized OpenAI-compatible endpoint.

Because Anthropic requires explicit prompt-cache markers, we need a provider configuration file setting `caching: "auto"` so that Vercel adds the markers. To control costs, the [vercel_ai_gateway_cached.json](vercel_ai_gateway_cached.json) file will also be used as an allow list for Anthropic models.

## Pricing Tables

> [!IMPORTANT]
> This information was compiled on 23 December 2026 using the non-promotional prices published at the time.

The tables are a pricing snapshot in USD per million tokens. Prompt ranges count input tokens per request. A dash indicates the catalog publishes no separate rate for that field. Check the latest rates when reviewing the allow list. See [Vercel AI Gateway model catalog](https://ai-gateway.vercel.sh/v1/models).

### Anthropic

> [!WARNING]
> Vercel **only** adds the cache markers for Claude when `providerOptions.gateway.caching` is set to `"auto"`. See [Vercel Docs: prompt caching](https://vercel.com/docs/ai-gateway/models-and-providers/automatic-caching).

| Model ID | Prompt tokens | Input | Output | Cache read | Cache write |
| --- | ---: | ---: | ---: | ---: | ---: |
| `anthropic/claude-sonnet-5` | All | 2.00 | 10.00 | 0.20 | 2.50 |
| `anthropic/claude-sonnet-5.5` | All | 2.00 | 10.00 | 0.10 | 2.50 |
| `anthropic/claude-sonnet-5.6` | All | 2.00 | 10.00 | 0.10 | 2.50 |
| `anthropic/claude-opus-5` | All | 5.00 | 25.00 | 0.50 | 6.25 |
| `anthropic/claude-opus-5.5` | All | 4.00 | 20.00 | 0.20 | 5.00 |
| `anthropic/claude-opus-5.6` | All | 4.00 | 20.00 | 0.20 | 5.00 |
| `anthropic/claude-haiku-5.5` | ≤ 100,000 | 0.10 | 0.50 | 0.01 | 0.125 |
| `anthropic/claude-haiku-5.5` | ≥ 100,001 | 0.50 | 2.50 | 0.05 | 0.625 |

### OpenAI

| Model ID | Prompt tokens | Input | Output | Cache read | Cache write |
| --- | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.2-codex` | All | 1.75 | 14.00 | 0.175 | — |
| `openai/gpt-5.3-codex` | All | 1.75 | 14.00 | 0.175 | — |
| `openai/gpt-5.4` | ≤ 271,999 | 2.50 | 15.00 | 0.25 | — |
| `openai/gpt-5.4` | ≥ 272,000 | 5.00 | 22.50 | 0.50 | — |
| `openai/gpt-6-sol` | ≤ 272,000 | 2.00 | 10.00 | 0.20 | 2.50 |
| `openai/gpt-6-sol` | ≥ 272,001 | 4.00 | 15.00 | 0.40 | 5.00 |
| `openai/gpt-6.1-sol` | ≤ 272,000 | 2.00 | 10.00 | 0.10 | 2.50 |
| `openai/gpt-6.1-sol` | ≥ 272,001 | 4.00 | 15.00 | 0.20 | 5.00 |
| `openai/gpt-6.2-sol` | ≤ 272,000 | 2.00 | 10.00 | 0.10 | 2.50 |
| `openai/gpt-6.2-sol` | ≥ 272,001 | 4.00 | 15.00 | 0.20 | 5.00 |
| `openai/gpt-5.6-sol` | ≤ 271,999 | 5.00 | 30.00 | 0.50 | 6.25 |
| `openai/gpt-5.6-sol` | ≥ 272,000 | 10.00 | 45.00 | 1.00 | 12.50 |
| `openai/gpt-6.2-astra` | ≤ 272,000 | 8.00 | 40.00 | 0.40 | 10.00 |
| `openai/gpt-6.2-astra` | ≥ 272,001 | 16.00 | 60.00 | 0.80 | 20.00 |
| `openai/gpt-6.3-astra` | ≤ 272,000 | 8.00 | 40.00 | 0.40 | 10.00 |
| `openai/gpt-6.3-astra` | ≥ 272,001 | 16.00 | 60.00 | 0.80 | 20.00 |

> [!IMPORTANT]
> The GPT Astra rows are included for **pricing reference ONLY**.

### Google

| Model ID | Use cases | Context window | Input | Output | Cache read | Cache write |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `google/gemini-helium` | Scoped coding tasks, focused PR and security reviews | 1,048,576 | 1.50 | 7.50 | 0.075 | — |
| `google/gemini-3.8-flash` | Fast diff summaries, style checks, and lint report summaries | 1,000,000 | 1.50 | 7.50 | 0.15 | — |
| `google/gemini-decision-2` | PR triage, workflow routing, and rubric-based checks | 262,144 | 0.10 | 0.00 | — | — |
| `google/gemini-4-neon` | Complex debugging and architectural PR review | 1,000,000 | 3.00 | 15.00 | 0.15 | — |
| `google/gemini-4-carbon` | Multi-file refactors and long-running engineering tasks | 1,000,000 | 4.00 | 20.00 | 0.20 | — |

Gemini Decision 2 (not used as of 23.12.2026) returns structured decisions through the Decisions API and generates zero output tokens. [Vercel Gemini Decision 2 guide](https://vercel.com/i/what-is-gemini-decision-2)
