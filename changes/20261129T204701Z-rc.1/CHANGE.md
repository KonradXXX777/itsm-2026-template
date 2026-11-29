---
lab6_change:
  id: CHG-20261129T204701Z
  candidate: "itsmlab.local/lab6-candidate:a6281c8909f6"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: canary
  change_type: normal
  risk: medium
  rollback_plan: "Restore all routing to the running stable service in one Caddy update. For flag releases also turn off the feature in flagd."
  started: 2026-11-29T20:47:01Z
  finished: 2026-11-29T20:47:13Z
  outcome: rolled-back
  reason: "No observed search progress for at least 7s in shadow"
  actions:
    - {at: 2026-11-29T20:47:01Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:47:01Z, action: "Read the stable search count, 5xx and latency histogram over the recent 15 seconds", autonomy: read-only}
    - {at: 2026-11-29T20:47:01Z, action: "Apply svcdesk-2-1 at 100 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:47:01Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
    - {at: 2026-11-29T20:47:01Z, action: "Start the authorized candidate at zero user weight", autonomy: approve-then-act, approval: "Caller invoked deploy.sh for itsmlab.local/lab6-candidate:a6281c8909f6 within the Lab 6 release procedure"}
    - {at: 2026-11-29T20:47:02Z, action: "Wait for a successful Prometheus scrape after candidate startup", autonomy: read-only}
    - {at: 2026-11-29T20:47:02Z, action: "Capture the Prometheus counter baseline before shadow", autonomy: read-only}
    - {at: 2026-11-29T20:47:02Z, action: "Apply Caddy weights 0 0 100 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:47:02Z, action: "Read Prometheus in shadow: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:04Z, action: "Read Prometheus in shadow: completed=24, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:06Z, action: "Read Prometheus in shadow: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:08Z, action: "Read Prometheus in shadow: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:11Z, action: "Read Prometheus in shadow: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:13Z, action: "Read Prometheus in shadow: completed=40, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:47:13Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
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
