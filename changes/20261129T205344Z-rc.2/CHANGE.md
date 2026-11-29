---
lab6_change:
  id: CHG-20261129T205344Z
  candidate: "itsmlab.local/lab6-candidate:e468081be5b5"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: flag
  change_type: normal
  risk: medium
  rollback_plan: "Restore all routing to the running stable service in one Caddy update. For flag releases also turn off the feature in flagd."
  started: 2026-11-29T20:53:44Z
  finished: 2026-11-29T20:54:56Z
  outcome: promoted
  reason: "All configured phases met the sample size, progress and SLO burn limits"
  actions:
    - {at: 2026-11-29T20:53:44Z, action: "Apply Caddy weights 100 0 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:53:44Z, action: "Read the stable search count, 5xx and latency histogram over the recent 15 seconds", autonomy: read-only}
    - {at: 2026-11-29T20:53:44Z, action: "Apply svcdesk-2-1 at 0 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:53:44Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
    - {at: 2026-11-29T20:53:45Z, action: "Start the authorized candidate at zero user weight", autonomy: approve-then-act, approval: "Caller invoked deploy.sh for itsmlab.local/lab6-candidate:e468081be5b5 within the Lab 6 release procedure"}
    - {at: 2026-11-29T20:53:46Z, action: "Wait for a successful Prometheus scrape after candidate startup", autonomy: read-only}
    - {at: 2026-11-29T20:53:46Z, action: "Apply Caddy weights 0 100 0 and read back the result", autonomy: closed-loop}
    - {at: 2026-11-29T20:53:46Z, action: "Capture the Prometheus counter baseline before flag", autonomy: read-only}
    - {at: 2026-11-29T20:53:46Z, action: "Apply svcdesk-2-1 at 10 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:53:48Z, action: "Read Prometheus in flag: completed=0, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:53:50Z, action: "Read Prometheus in flag: completed=8, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:53:52Z, action: "Read Prometheus in flag: completed=18, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:53:54Z, action: "Read Prometheus in flag: completed=27, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:53:56Z, action: "Read Prometheus in flag: completed=35, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:53:58Z, action: "Read Prometheus in flag: completed=44, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:00Z, action: "Read Prometheus in flag: completed=49, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:02Z, action: "Read Prometheus in flag: completed=55, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:04Z, action: "Read Prometheus in flag: completed=63, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:06Z, action: "Read Prometheus in flag: completed=73, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:08Z, action: "Read Prometheus in flag: completed=83, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:11Z, action: "Read Prometheus in flag: completed=97, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:13Z, action: "Read Prometheus in flag: completed=108, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:15Z, action: "Read Prometheus in flag: completed=114, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:17Z, action: "Read Prometheus in flag: completed=125, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:19Z, action: "Read Prometheus in flag: completed=136, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:21Z, action: "Read Prometheus in flag: completed=147, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:23Z, action: "Read Prometheus in flag: completed=165, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:25Z, action: "Read Prometheus in flag: completed=175, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:27Z, action: "Read Prometheus in flag: completed=191, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:29Z, action: "Read Prometheus in flag: completed=199, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:31Z, action: "Read Prometheus in flag: completed=200, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:31Z, action: "Pass flag with 200 completed searches within both limits", autonomy: closed-loop}
    - {at: 2026-11-29T20:54:31Z, action: "Capture the Prometheus counter baseline before flag", autonomy: read-only}
    - {at: 2026-11-29T20:54:31Z, action: "Apply svcdesk-2-1 at 35 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:54:33Z, action: "Read Prometheus in flag: completed=21, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:35Z, action: "Read Prometheus in flag: completed=49, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:37Z, action: "Read Prometheus in flag: completed=79, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:39Z, action: "Read Prometheus in flag: completed=114, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:41Z, action: "Read Prometheus in flag: completed=142, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:43Z, action: "Read Prometheus in flag: completed=169, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:45Z, action: "Read Prometheus in flag: completed=188, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:47Z, action: "Read Prometheus in flag: completed=221, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:49Z, action: "Read Prometheus in flag: completed=243, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:51Z, action: "Read Prometheus in flag: completed=273, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:53Z, action: "Read Prometheus in flag: completed=305, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:55Z, action: "Read Prometheus in flag: completed=332, 5xx=0, over 0.2s=0", autonomy: read-only}
    - {at: 2026-11-29T20:54:55Z, action: "Pass flag with 332 completed searches within both limits", autonomy: closed-loop}
    - {at: 2026-11-29T20:54:55Z, action: "Apply svcdesk-2-1 at 100 percent through flagd", autonomy: closed-loop}
    - {at: 2026-11-29T20:54:55Z, action: "Verify the terminal feature flag state through OFREP", autonomy: read-only}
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
