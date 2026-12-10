---
name: factory-heartbeat
description: The continuity engine — a scheduled routine that wakes periodically and calls /factory run to push the next Linear card forward, so features ship unattended. Subscription-billed with limit-aware self-pause. Currently DISABLED by default; enable only after Phase-3 billing measurement.
---

# factory-heartbeat

A lightweight watchdog that keeps the factory moving without you babysitting it. Each wake does one cheap thing: advance the next card by one step (or confirm there's nothing to do and reschedule).

## What one wake does

1. Run **`/factory run`** once (advance the next actionable card one idempotent step, then exit).
2. If the queue is empty → reschedule the next wake ~30 min out (idle poll is nearly free).
3. If work happened → reschedule sooner (~5–10 min) while a card is mid-flight (adaptive cadence).

## Limit-aware self-pause (the key behavior)

The heartbeat shares your **Pro subscription** pool — no API key, ~$0 extra. When it hits or nears the usage limit:

1. Read the **reset timestamp** from the rate-limit / usage-limit signal.
2. **Reschedule the next wake to just after that reset** instead of waking into errors.
3. Comment once on the in-flight card ("paused until <reset>") so the board shows why nothing is moving.

This is *correct* behavior, not a failure: the build work needs the same Pro pool, so there is genuinely nothing to do until the limit refreshes. The factory builds whenever you have Pro budget and sleeps the rest of the time.

## Billing modes

- **Subscription (default, v1):** shares the Pro pool, pauses at the cap. No API wiring. **Use this.**
- **API (later upgrade, NOT built in v1):** bill the routine to API credits so the factory keeps *building* past the Pro cap — real per-token $, deliberate opt-in. Revisit only after Phase-3 numbers justify it.

## Status: DISABLED until Phase 3

Per `plans/2026-05-29-agent-factory.html`, the cron stays off until one real feature has run on the subscription and we've read actual token numbers. To enable later, use the `schedule` skill to create a routine roughly like:

- **name:** `factory-heartbeat`
- **schedule:** every 30 min (tune)
- **prompt:** `/factory run` (with the limit-aware-pause + adaptive-cadence rules above)
- **billing:** subscription

Optional **daily budget guard:** if an explicit token/$ ceiling is set, the heartbeat adds the `blocked` label to the active card and stops for the day when the ceiling is hit.

## Related
- `feature-factory` — what `/factory run` does each wake.
- `schedule` skill — how to actually create/enable the routine when ready.
