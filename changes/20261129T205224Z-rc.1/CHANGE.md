---
lab6_change:
  id: CHG-20261129T205224Z
  candidate: "itsmlab.local/lab6-candidate:a6281c8909f6"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: flag
  change_type: normal
  risk: medium
  rollback_plan: "Restore all routing to the running stable service in one Caddy update. For flag releases also turn off the feature in flagd."
  started: 2026-11-29T20:52:24Z
  finished: 2026-11-29T20:52:49Z
  outcome: rolled-back
  reason: "No observed search progress for at least 7s in flag"
  actions:
    - {at: 2026-11-29T20:52:25Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:25Z, action: "Read the stable search count, 5xx and latency histogram over the recent 15 seconds", autonomy: read-only}
    - {at: 2026-11-29T20:52:25Z, action: "Apply svcdesk-2-1 at 0 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:25Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
    - {at: 2026-11-29T20:52:26Z, action: "Start the authorized candidate at zero user weight", autonomy: approve-then-act, approval: "Caller invoked deploy.sh for itsmlab.local/lab6-candidate:a6281c8909f6 within the Lab 6 release procedure"}
    - {at: 2026-11-29T20:52:27Z, action: "Wait for a successful Prometheus scrape after candidate startup", autonomy: read-only}
    - {at: 2026-11-29T20:52:27Z, action: "Apply Caddy weights 0 100 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:27Z, action: "Capture the Prometheus counter baseline before flag", autonomy: read-only}
    - {at: 2026-11-29T20:52:27Z, action: "Apply svcdesk-2-1 at 10 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:29Z, action: "Read Prometheus in flag: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:31Z, action: "Read Prometheus in flag: completed=7, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:33Z, action: "Read Prometheus in flag: completed=17, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:35Z, action: "Read Prometheus in flag: completed=26, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:37Z, action: "Read Prometheus in flag: completed=30, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:39Z, action: "Read Prometheus in flag: completed=36, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:41Z, action: "Read Prometheus in flag: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:43Z, action: "Read Prometheus in flag: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:45Z, action: "Read Prometheus in flag: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:47Z, action: "Read Prometheus in flag: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:49Z, action: "Read Prometheus in flag: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:52:49Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:49Z, action: "Apply svcdesk-2-1 at 0 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:52:49Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
---
# Change record

## Why this change type

This is a normal change. The caller selects and authorizes the candidate before invoking the controller. The
controller can then make the traffic decisions within the documented limits. Repeated evidence on fresh
candidates and a service-owner review would support pre-authorization of the procedure as a standard change.

## Risk and what bounds it

The candidate can return errors, answer beyond the client deadline or stop completing work. The shadow sends
only stable answers to users. The first exposed phase sends about four searches per second to new behavior.
Seven seconds without observed progress plus a scrape or update delay leaves roughly 36 to 44 exposed searches
at that weight. This is an estimate under the lab traffic profile. The stable build remains running, and Caddy
switches back in one update. Every decision and its supporting measurements appear in the timeline and run log.
