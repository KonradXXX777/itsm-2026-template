---
lab6_change:
  id: CHG-20261129T204807Z
  candidate: "itsmlab.local/lab6-candidate:e468081be5b5"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: canary
  change_type: normal
  risk: medium
  rollback_plan: "Restore all routing to the running stable service in one Caddy update. For flag releases also turn off the feature in flagd."
  started: 2026-11-29T20:48:07Z
  finished: 2026-11-29T20:49:32Z
  outcome: promoted
  reason: "All configured phases met the sample size, progress and SLO burn limits"
  actions:
    - {at: 2026-11-29T20:48:08Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:48:08Z, action: "Read the stable search count, 5xx and latency histogram over the recent 15 seconds", autonomy: read-only}
    - {at: 2026-11-29T20:48:08Z, action: "Apply svcdesk-2-1 at 100 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:48:08Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
    - {at: 2026-11-29T20:48:08Z, action: "Start the authorized candidate at zero user weight", autonomy: approve-then-act, approval: "Caller invoked deploy.sh for itsmlab.local/lab6-candidate:e468081be5b5 within the Lab 6 release procedure"}
    - {at: 2026-11-29T20:48:09Z, action: "Wait for a successful Prometheus scrape after candidate startup", autonomy: read-only}
    - {at: 2026-11-29T20:48:09Z, action: "Capture the Prometheus counter baseline before shadow", autonomy: read-only}
    - {at: 2026-11-29T20:48:09Z, action: "Apply Caddy weights 0 0 100 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:48:09Z, action: "Read Prometheus in shadow: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:11Z, action: "Read Prometheus in shadow: completed=76, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:13Z, action: "Read Prometheus in shadow: completed=156, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:15Z, action: "Read Prometheus in shadow: completed=236, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:17Z, action: "Read Prometheus in shadow: completed=316, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:19Z, action: "Read Prometheus in shadow: completed=396, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:21Z, action: "Read Prometheus in shadow: completed=477, 5xx=2, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:23Z, action: "Read Prometheus in shadow: completed=555, 5xx=2, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:25Z, action: "Read Prometheus in shadow: completed=636, 5xx=2, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:27Z, action: "Read Prometheus in shadow: completed=716, 5xx=2, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:27Z, action: "Pass shadow with 716 completed searches within both limits", autonomy: closed-loop}
    - {at: 2026-11-29T20:48:27Z, action: "Capture the Prometheus counter baseline before weighted", autonomy: read-only}
    - {at: 2026-11-29T20:48:27Z, action: "Apply Caddy weights 90 10 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:48:27Z, action: "Read Prometheus in weighted: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:29Z, action: "Read Prometheus in weighted: completed=18, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:31Z, action: "Read Prometheus in weighted: completed=28, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:33Z, action: "Read Prometheus in weighted: completed=38, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:35Z, action: "Read Prometheus in weighted: completed=48, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:37Z, action: "Read Prometheus in weighted: completed=48, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:39Z, action: "Read Prometheus in weighted: completed=58, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:41Z, action: "Read Prometheus in weighted: completed=68, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:43Z, action: "Read Prometheus in weighted: completed=78, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:45Z, action: "Read Prometheus in weighted: completed=88, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:47Z, action: "Read Prometheus in weighted: completed=88, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:49Z, action: "Read Prometheus in weighted: completed=98, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:51Z, action: "Read Prometheus in weighted: completed=108, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:53Z, action: "Read Prometheus in weighted: completed=118, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:55Z, action: "Read Prometheus in weighted: completed=128, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:48:57Z, action: "Read Prometheus in weighted: completed=128, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:00Z, action: "Read Prometheus in weighted: completed=138, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:02Z, action: "Read Prometheus in weighted: completed=148, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:04Z, action: "Read Prometheus in weighted: completed=158, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:06Z, action: "Read Prometheus in weighted: completed=168, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:08Z, action: "Read Prometheus in weighted: completed=168, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:10Z, action: "Read Prometheus in weighted: completed=178, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:10Z, action: "Pass weighted with 178 completed searches within both limits", autonomy: closed-loop}
    - {at: 2026-11-29T20:49:10Z, action: "Capture the Prometheus counter baseline before weighted", autonomy: read-only}
    - {at: 2026-11-29T20:49:10Z, action: "Apply Caddy weights 65 35 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:49:10Z, action: "Read Prometheus in weighted: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:12Z, action: "Read Prometheus in weighted: completed=10, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:14Z, action: "Read Prometheus in weighted: completed=45, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:16Z, action: "Read Prometheus in weighted: completed=74, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:18Z, action: "Read Prometheus in weighted: completed=89, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:20Z, action: "Read Prometheus in weighted: completed=115, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:22Z, action: "Read Prometheus in weighted: completed=150, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:24Z, action: "Read Prometheus in weighted: completed=185, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:26Z, action: "Read Prometheus in weighted: completed=214, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:28Z, action: "Read Prometheus in weighted: completed=228, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:30Z, action: "Read Prometheus in weighted: completed=255, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:32Z, action: "Read Prometheus in weighted: completed=290, 5xx=1, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:49:32Z, action: "Pass weighted with 290 completed searches within both limits", autonomy: closed-loop}
    - {at: 2026-11-29T20:49:32Z, action: "Apply Caddy weights 0 100 0 and read back the result", autonomy: closed-loop}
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
