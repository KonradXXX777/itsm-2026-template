---
lab6_blast_radius:
  postmortem_action:
    bug: ITSM-406
    commit: 544f945cbd8c7681c33224638b270d62be4069ca
---
<!-- ai-generated: 100% - Codex derived the gate bounds and interpreted the checker measurements. -->

# Lab 6 release gate and blast radius

## Gate

The baseline is the accepted Lab 3 SLO from receipt #255 at commit
`75294daae6dedc08ecfbe6a925d71cc39db09515`. It measures a 30-day window, 99% availability and
99% of searches within 0.2 s. The same histogram ladder in both tracks contains the exact 0.2 s boundary.
Availability burn 8 allows 8 × (1 − 0.99) = **8%** 5xx. Latency burn 12 allows **12%** above the
bucket boundary. Both limits are below the 30% lower bound of the seeded errors and slow candidates.
The runner measured 0.21% stable 5xx and 0.00% over 200 ms in 4,808 Core warm-up answers. The limits
have substantial margin above that observed floor. The warm-up sample does not guarantee the same
tail behavior in production.

The gate reads the stable build's recent 15-second availability and latency before starting the candidate.
It requires at least 20 observations and uses half of each candidate limit as a preflight guard. Each phase
takes a counter baseline and reads completed, errored and fast searches in one Prometheus evaluation every
two seconds. Subtracting the counters isolates the phase. The next step requires 150 completions and both
shares within limits. A phase can fail earlier with at least 20 completions and either at least five errors
beyond 8% or ten slow searches beyond 12%. At 40 searches/s the 18-second mirror sends about 720 searches. The
10% step sees about 168 in 42 seconds and the 35% step sees about 308 in 22 seconds. Actual counts can lag by
a scrape or an unfinished search. Both ramp schedules leave margin for multiple full traffic buckets.

The early floors limit the effect of a single ordinary 5xx or a few slow responses. Every additional look
offers another chance to react to a transient fluctuation. End-of-phase decisions use both raw SLI limits
even if an early floor was never crossed. Seven seconds without growth in observed completions triggers
rollback, including when the API is unavailable or the series is empty. Empty failure and latency buckets
contribute zero observations. Passage still requires a growing denominator and a completed sample. A healthy
process endpoint and a quiet error counter can coexist with stalled searches. Each trust-building phase requires
over 120 completed searches, beyond the published maximum onset of a hang.

## Blast radius

The estimates below use `failures ≈ c + R × w × q × D`, with `R = 40` scheduled searches/s, `w` the
share that can encounter new behavior, `q` the release-induced failure fraction on that path and `D`
the response delay of the gate. The term `c` counts failures users must pay for while evidence accrues.
Shadow observations from discarded copies therefore have `c = 0` and `w = 0`. The measured radius is
the runner's headerless failures plus candidate 5xx in excess of the estimated shared dependency floor.
Each row links to the run's directory, which also contains the automated change record and decision log.

| Practice run | Behavior | Outcome | c | w | q | D (s) | Estimated | Measured |
|---|---|---|---:|---:|---:|---|---:|---:|
| [rc.1 canary](changes/20261129T204701Z-rc.1/) | Hang | Rollback | 0 | 0 | 1 after onset | ~7–11 | 0 | 0 |
| [rc.2 canary](changes/20261129T204807Z-rc.2/) | Healthy | Promote | 0 | 0.10 → 0.35 → 1 | 0 excess | N/A | 0 | 1 |
| [rc.3 canary](changes/20261129T205027Z-rc.3/) | Slow | Rollback | 0 | 0 | ~0.30 (26/87 observed slow) | ~4 from mirror start | 0 | 0 |
| [rc.4 canary](changes/20261129T205127Z-rc.4/) | Errors | Rollback | 0 | 0 | ~0.35 (28/81 observed errors) | ~2 from mirror start | 0 | 0 |
| [rc.1 flag](changes/20261129T205224Z-rc.1/) | Hang | Rollback | 0 | 0.10 | 1 after onset | ~7–12 | 28–48 | 49 |
| [rc.2 flag](changes/20261129T205344Z-rc.2/) | Healthy | Promote | 0 | 0.10 → 0.35 → 1 | 0 excess | N/A | 0 | 0 |

The shadow run stopped after the hung build's 40 completions and delivered zero candidate answers to users in
each failed release. For the slow variant, completion arrives later than the user's 1-second deadline. The shadow
keeps that lag in evidence gathering outside the user path. The healthy canary had 13 consecutive partial-traffic
buckets and 4 candidate 5xx, versus 3 predicted from the stable share. That difference of one is consistent with
sampling noise in the shared dependency. The healthy flag run delivered 9 candidate 5xx against a floor of 12,
which the runner clipped to zero excess.

The flag hang's 49 failures were headerless. Two candidate 5xx were covered by the baseline floor. A 2-second
scrape, 2-second polling and time to apply routing add to the 7-second inactivity bound. The ramp uses random
per-search targeting, so its realized rate can exceed four on-variant requests/s in short intervals. That
variation can account for the measured 49 just above the estimate of 28–48. At exposure 35%, 11 seconds of hanging
traffic would already cost about 154 requests. Requiring more than 120 completions at the first weight keeps
this seeded hang from reaching the second step. Evaluate that limit again if the expected failure's onset
changes or if the real offered rate exceeds the rehearsal rate.

## Change classification

The records classify this as a normal change with medium risk. The caller selects and authorizes the
specific image before invoking the procedure, which is the recorded approve-then-act boundary. Reading
the control and candidate telemetry or checking OFREP is read-only. Weights, flag percentages and verdicts
are closed-loop because the controller applies them under policy and makes each decision from observations.
The stable container keeps running during the rollout. If telemetry or progress is insufficient, the
controller restores stable routing and checks the accepted configuration before emitting a rollback outcome.

For repeatable production pre-authorization I would require demonstrated rollback across dependency and
proxy faults, verified capacity under duplicated shadow traffic, and a service-owner review of the traffic
limits and operating scope. A change to the SLO, proxy behavior or persistence model would require its own
assessment. The per-run record captures the authorization boundary, readbacks, sample counts and reason for
the decision so that a reviewer can audit how exposure was bounded.

## Local verification

From the repository root with Docker Desktop running:

```sh
./itsmlab.sh verify 6 --json report.json
./itsmlab.sh release 6 2 --seed p04
```

The first command runs the complete practice suite. The second reruns a single weighted release with a
different practice assignment. Use `--save` when collecting new evidence. The saved run records under
`changes/` accompany the submitted commit.

## Postmortem action

Lab 4 receipt #321 records `ITSM-406`: replay slow-checkout scenarios to tune the 319-second detection
delay without paging on healthy traffic fluctuations. Here that follow-up is applied to the release gate and
its knowledge-base search workload. Commit `544f945` adds the two-track histogram and the scripted
slow-response rehearsal. It requires an observed stable baseline first, then mirrors traffic and applies
separate latency and error thresholds with minimum samples. The practice runner gives the same background
traffic to a slow candidate and a healthy candidate. The slow run withdrew the release 4 seconds after
shadow started, with 26 of 87 responses over 200 ms and zero user-visible release failures. The healthy
candidate advanced after 716 shadow completions and then passed both weighted steps. This exercises the
same detection question on svcdesk search. Tuning the original OpenTelemetry checkout pager would require
repeating the experiment on that service with its own request histogram.
