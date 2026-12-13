---
lab7_ai_draft:
  source: ai
  tool: "Ollama 0.40.2, Qwen3 1.7B (qwen3:1.7b, 8f68893c685c), local Docker, 2026-12-13"
  verdict: refuted
  slice: practice
  slice_sha256: fd55ad9aaebfb382484d237f4bd49165ab0fcc35b466052f3db4cd7bb586c901
  scylla_yaml_sha256: 5806b13274cf2500f400e389d3280996e4797d7a83131a08925d5a6522f92766
  buckets: {events_by_repo: 1, events_by_actor: 1}
  reason: "ScyllaDB refused CREATE TABLE events_by_repo (2200). No keyspace has been specified. The draft creates gh but never selects it."
lab7_stress:
  image: scylladb/cassandra-stress:3.21.1
  command: 'write n=60000 cl=QUORUM -schema "replication(strategy=NetworkTopologyStrategy,replication_factor=3)" -rate threads=32 fixed=2000/s -node 172.28.70.11 -mode native cql3'
  op_rate: 1945
  p99_ms: 3.8
  p999_ms: 54.1
  max_ms: 84.0
---
<!-- ai-generated: 100% - Codex ran the experiments and wrote the analysis using local results and the course template. -->

# Lab 7 · ScyllaDB 2026.4.1 on Docker Desktop (arm64)

## AI draft

**Refuted at schema creation.** The first response to the unmodified course prompt is in
`db/ai-model-proposal.cql` with only the Markdown fences removed. Qwen3 created `gh` with three replicas in
`datacenter1`. Its three unqualified table names needed a preceding `USE gh`. The rack warning was harmless.
The three server errors left zero tables to load. An empty set of guardrails here cannot validate the design.

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh < db/ai-model-proposal.cql
<stdin>:17:InvalidRequest: Error from server: code=2200 [Invalid query] message="No keyspace has been specified. USE a keyspace, or explicitly specify keyspace.tablename"
<stdin>:31:InvalidRequest: Error from server: code=2200 [Invalid query] message="No keyspace has been specified. USE a keyspace, or explicitly specify keyspace.tablename"
<stdin>:41:InvalidRequest: Error from server: code=2200 [Invalid query] message="No keyspace has been specified. USE a keyspace, or explicitly specify keyspace.tablename"

Warnings :
Keyspace 'gh' is not RF-rack-valid: the replication factor doesn't match the rack count in at least one datacenter. A rack failure may reduce availability. For more context, see: https://docs.scylladb.com/manual/stable/reference/glossary.html#term-RF-rack-valid-keyspace.

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT table_name FROM system_schema.tables WHERE keyspace_name = 'gh';"

 table_name
------------


(0 rows)
$ ./itsmlab.sh load 7 --keyspace-from db/ai-model-proposal.cql
itsmlab: error: ai-model-proposal.cql creates a table without a keyspace and no `USE` before it
$ ./itsmlab.sh guardrails 7 --keyspace gh
no table in gh
```

Even with a keyspace selected, the first two tables partition by repository or actor alone and cluster by
`(day, hour, minute)`. Both declare a regular `bucket` column without giving B, so the replay default is 1.
Neither has `event_id` in the key. Grouping the 66,249 inputs by those proposed keys yields just **37,269**
distinct actor rows and **48,540** repository rows. Repeated writes to the same minute would collapse
28,980 and 17,709 events respectively. For example, all 21 bot events in the first two seconds map to one
row. The time column required for the range is outside the clustering key. Raising the volume to the D-05
bounds cannot fix the missing keyspace or this loss of identity. The ticket draft partitions by ticket and
clusters by day and phase. I kept ticket locality and the replication policy, then used the event instant
and phase for the ticket key and separate bucketed keys for the archive.

## Guardrails

On the practice window of 15 January 2025, 15:00–15:15 UTC, these were the instructor table's results.

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh < db/instructor-hot-partition.cql

Warnings :
Keyspace 'instructor' is not RF-rack-valid: the replication factor doesn't match the rack count in at least one datacenter. A rack failure may reduce availability. For more context, see: https://docs.scylladb.com/manual/stable/reference/glossary.html#term-RF-rack-valid-keyspace.

$ ./itsmlab.sh load 7 --keyspace-from db/instructor-hot-partition.cql
itsmlab: loading the tables of instructor-hot-partition.cql at 172.28.70.11:9042, 172.28.70.12:9042, 172.28.70.13:9042 with the practice slice (66249 events); B for a bucket column from nowhere: 1
instructor.events_by_repo: 66249 rows in 14.9 s (repo, created_at, event_id, actor, type)
instructor.events_by_actor: 66249 rows in 16.2 s (actor, created_at, event_id, repo, type)
next: `itsmlab guardrails 7 --keyspace <keyspace>` flushes every node and shows what the database recorded
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"

 keyspace_name | table_name | partition_key | rows | partition_size
---------------+------------+---------------+------+----------------


(0 rows)
$ docker compose -f ring/compose.yml exec -T n1 nodetool flush instructor

$ docker compose -f ring/compose.yml exec -T n2 nodetool flush instructor

$ docker compose -f ring/compose.yml exec -T n3 nodetool flush instructor

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"

 keyspace_name | table_name      | partition_key       | rows  | partition_size
---------------+-----------------+---------------------+-------+----------------
    instructor | events_by_actor | github-actions[bot] | 10792 |         714471

(1 rows)
$ docker compose -f ring/compose.yml exec -T n2 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"

 keyspace_name | table_name      | partition_key       | rows  | partition_size
---------------+-----------------+---------------------+-------+----------------
    instructor | events_by_actor | github-actions[bot] | 10792 |         714471

(1 rows)
$ docker compose -f ring/compose.yml exec -T n3 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"

 keyspace_name | table_name      | partition_key       | rows  | partition_size
---------------+-----------------+---------------------+-------+----------------
    instructor | events_by_actor | github-actions[bot] | 10792 |         714471

(1 rows)
```

The first read found no record while the writes were in memory. Each flush wrote an SSTable and exposed
its local large-data metadata. With RF 3 on three nodes, all three reported the same **10,792 distinct
events** of one bot. These are three replicas of one partition. Its 714,471 bytes are below 1 MiB, so the
row threshold alone explains the warning. Splitting a load across flushes could mask an oversized
partition until compaction, which is why I loaded once before flushing all three nodes.

## Model

```cql
SELECT event_id FROM activity.events_by_repo
WHERE repo = :repo AND day = :day AND bucket IN :buckets
AND created_at >= :from_ts AND created_at < :to_ts;

SELECT event_id FROM activity.events_by_actor
WHERE actor = :actor AND day = :day AND bucket IN :buckets
AND created_at >= :from_ts AND created_at < :to_ts;

SELECT at, phase FROM activity.events_by_ticket WHERE ticket_id = :ticket_id;
```

Each archive read binds the full partition key. For each bucket it seeks the first clustering column
`created_at` and stops before the exclusive upper bound. Adjacent windows can share an endpoint without
duplicating it. The numeric `event_id` breaks same-second ties. Two projections cost two writes per event,
but neither needs a join, filtering or a scan across unrelated actors or repositories.

| Table | Partition key | Clustering columns | B | Rows per partition at the D-05 limit | Margin to 1,000 |
|---|---|---|---:|---|---:|
| events_by_repo | repo, day, bucket | created_at, event_id | 3 | mean 500, σ ≈ 18.26 | 500 above mean |
| events_by_actor | actor, day, bucket | created_at, event_id | 24 | mean 500, σ ≈ 21.89 | 500 above mean |
| events_by_ticket | ticket_id | at, phase | — | at most 4 | at least 996 |

**Sizing the two reads.** I targeted half the row limit at peak to absorb uneven remainders.
For the busiest actor, 12,000 / 500 gives B = 24. For the busiest repository, 1,500 / 500 gives
B = 3. The global 70,000 limit cannot all land under one actor or repository in a D-05 slice.
Using approximately uniform independent remainders, one bucket has standard deviation
`sqrt(n × (1/B) × (1 − 1/B))`. Even a bucket six standard deviations high would hold about 631
actor rows or 610 repository rows. This is a risk estimate. D-05 gives no mathematical guarantee
about remainders, and strongly correlated IDs could concentrate in a single bucket.

**What the data shows.** Run `python3 scripts/lab7_partition_stats.py` after `./itsmlab.sh slice 7`.
The busiest actor's 10,792 events split into 412–485 per bucket, and the busiest repository's 521
into 154–192. Across **all** keys, the maxima were 485 and 192. With B = 12 the bot would have
peaked at just 935 here, yet 12,000 / 12 would already put the mean at the threshold. Similarly
a single repository partition passes this sample and could reach 1,500 in another window.

The UTC day keeps different days apart. It does nothing to divide one 15-minute window.
Multiple windows on the same day could accumulate beyond this analysis, so continuous ingestion
would require sizing for the whole retention interval of each key or using shorter time partitions.
A single SELECT still visits 24 or 3 partitions, even for an almost empty time range. Moving to
32 and 4 would lower the observed peaks to 367 and 140, at a third more partition lookups per read.

**Tickets.** A ticket has at most one event per lifecycle phase in the Lab 2 stream. A single
partition holds all four, even across midnight. The test clock put creation and acknowledgment
at the same instant, and both survived because phase is part of the key. For equal times CQL
orders by phase, while the contract compares the set of pairs. Here is that read and the check
after loading both archive projections and the service stream.

```text
$ ./itsmlab.sh load 7
activity.events_by_repo: 66249 rows (the practice slice) in 5.5 s (repo, day, bucket, created_at, event_id, actor, org, type; bucket = event_id mod 3)
activity.events_by_actor: 66249 rows (the practice slice) in 5.7 s (actor, day, bucket, created_at, event_id, org, repo, type; bucket = event_id mod 24)
next: `itsmlab guardrails 7` flushes every node and shows what the database recorded
$ ./itsmlab.sh load 7 --tickets http://localhost:8080
activity.events_by_ticket: 10 rows (10 events of 4 tickets) in 0.0 s (ticket_id, at, phase, priority, state)
next: `itsmlab guardrails 7` flushes every node and shows what the database recorded
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT at, phase FROM activity.events_by_ticket WHERE ticket_id = '2b097de3-921e-4af9-9a32-20105d39f12e';"

 at                              | phase
---------------------------------+--------------
 2026-12-13 10:00:00.000000+0000 | acknowledged
 2026-12-13 10:00:00.000000+0000 |      created
 2026-12-13 10:10:00.000000+0000 |     resolved
 2026-12-13 10:12:00.000000+0000 |       closed

(4 rows)
$ ./itsmlab.sh guardrails 7 --keyspace activity
guardrails 7: 3 nodes flushed (activity) and read in 4 s
n1 (172.28.70.11): 0 record(s)
n2 (172.28.70.12): 0 record(s)
n3 (172.28.70.13): 0 record(s)
convicted:     none
not convicted: activity.events_by_actor, activity.events_by_repo, activity.events_by_ticket
```

## CAP

```text
$ docker compose -f ring/compose.yml stop n2 n3
 Container itsm-lab7-n3-1 Stopping
 Container itsm-lab7-n2-1 Stopping
 Container itsm-lab7-n2-1 Stopped
 Container itsm-lab7-n3-1 Stopped
$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack
UN 172.28.70.11 6.72 MiB  256    ?    e57d50c7-cdf4-4850-b9d2-e233b731032a rack1
DN 172.28.70.12 14.88 MiB 256    ?    fa289bf0-54f8-4ff6-b5df-80737196fbd4 rack1
DN 172.28.70.13 14.87 MiB 256    ?    1b0caa2f-9285-4572-9570-b921e681572a rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "CONSISTENCY ONE; SELECT event_id FROM activity.events_by_actor WHERE actor = 'github-actions[bot]' AND day = '2025-01-15' AND bucket IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23) AND created_at >= '2025-01-15 15:00:00+0000' AND created_at < '2025-01-15 15:00:02+0000';"
Consistency level set to ONE.

 event_id
-------------
 45588038448
 45588038808
 45588038284
 45588038670
 45588038096
 45588039128
 45588038097
 45588038818
 45588038220
 45588039013
 45588038655
 45588038776
 45588038824
 45588038153
 45588039065
 45588038682
 45588039114
 45588038155
 45588038539
 45588038325
 45588038902

(21 rows)
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "CONSISTENCY QUORUM; SELECT event_id FROM activity.events_by_actor WHERE actor = 'github-actions[bot]' AND day = '2025-01-15' AND bucket IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23) AND created_at >= '2025-01-15 15:00:00+0000' AND created_at < '2025-01-15 15:00:02+0000';"
<stdin>:1:NoHostAvailable: ('Unable to complete the operation against any hosts', {<Host: 172.28.70.11:9042 datacenter1>: Unavailable('Error from server: code=1000 [Unavailable exception] message="Cannot achieve consistency level for cl QUORUM. Requires 2, alive 1" info={\'consistency\': \'QUORUM\', \'required_replicas\': 2, \'alive_replicas\': 1}')})
Consistency level set to QUORUM.
$ docker compose -f ring/compose.yml exec -T n1 cqlsh --request-timeout=90 -e "CREATE TABLE activity.cap_probe (pk int PRIMARY KEY);"
<stdin>:1:NoHostAvailable: ('Unable to complete the operation against any hosts', {<Host: 172.28.70.11:9042 datacenter1>: <Error from server: code=0000 [Server error] message="group [c8594980-f738-11f1-b493-7184ba64121c] raft operation [read_barrier] timed out, there is no raft quorum, total voters count 3, alive voters count 1, dead voters [fa289bf0-54f8-4ff6-b5df-80737196fbd4,1b0caa2f-9285-4572-9570-b921e681572a]">})
$ docker compose -f ring/compose.yml start n2 n3
 Container itsm-lab7-n1-1 Waiting
 Container itsm-lab7-n1-1 Healthy
 Container itsm-lab7-n3-1 Starting
 Container itsm-lab7-n2-1 Starting
 Container itsm-lab7-n3-1 Started
 Container itsm-lab7-n2-1 Started
$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack
UN 172.28.70.11 14.89 MiB 256    ?    e57d50c7-cdf4-4850-b9d2-e233b731032a rack1
UN 172.28.70.12 14.88 MiB 256    ?    fa289bf0-54f8-4ff6-b5df-80737196fbd4 rack1
UN 172.28.70.13 14.87 MiB 256    ?    1b0caa2f-9285-4572-9570-b921e681572a rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless
```

The same two-second read produced 21 IDs with all replicas healthy and again at ONE with only
n1 alive. ONE can use n1's local copy. With data already written at ALL that copy had all 21 IDs.
A successful ONE read alone would give no such freshness guarantee for a concurrent update.

For RF 3 the QUORUM read needs floor(3/2) + 1 = 2 responses. The coordinator already knew that
n2 and n3 were down, so it refused the read in 0.56 s, including client startup. Lowering the
consistency level of an individual read changes what the data plane can serve during this outage.

Schema changes take a different path. Group 0 had only one of its three voters and could not
establish a majority for its Raft read barrier. I sent CREATE TABLE once. The server waited for a
majority to return and reported the failed barrier after 61.70 s including client startup. The
90-second client deadline let the server answer. A weaker data consistency level cannot restore
control-plane progress. After restart the same three addresses and host IDs returned to UN.

## Stress

```text
$ docker run --rm --network itsm-lab7_ring scylladb/cassandra-stress:3.21.1 write n=60000 cl=QUORUM -schema "replication(strategy=NetworkTopologyStrategy,replication_factor=3)" -rate threads=32 fixed=2000/s -node 172.28.70.11 -mode native cql3
Results:
Op rate                   :    1,945 op/s  [WRITE: 1,945 op/s]
Partition rate            :    1,945 pk/s  [WRITE: 1,945 pk/s]
Row rate                  :    1,945 row/s [WRITE: 1,945 row/s]
Latency mean              :    0.8 ms [WRITE: 0.8 ms]
Latency median            :    0.4 ms [WRITE: 0.4 ms]
Latency 95th percentile   :    1.5 ms [WRITE: 1.5 ms]
Latency 99th percentile   :    3.8 ms [WRITE: 3.8 ms]
Latency 99.9th percentile :   54.1 ms [WRITE: 54.1 ms]
Latency max               :   84.0 ms [WRITE: 84.0 ms]
Total partitions          :     60,000 [WRITE: 60,000]
Total errors              :          0 [WRITE: 0]
Total GC count            : 0
Total GC memory           : 0.000 KiB
Total GC time             :    0.0 seconds
Avg GC time               :    NaN ms
StdDev GC time            :    0.0 ms
Total operation time      : 00:00:30

END
```

The run completed 60,000 writes with zero errors. Throughput was 1,945 op/s, 2.75% below
the 2,000 op/s target. Each write needed two of the three replicas to acknowledge it. One
slow replica alone need not delay the client if the other two respond promptly.

The median was 0.4 ms. A p99 of 3.8 ms leaves roughly 600 writes in the slowest 1%.
At p99.9 (54.1 ms) that tail has narrowed to roughly 60 writes. The single largest observed
delay, 84.0 ms, was about 22 times p99. The interval counters locate the spike.

| Interval ending (s) | op/s | Median (ms) | p99 (ms) | Max (ms) |
|---:|---:|---:|---:|---:|
| 22 | 1,940 | 0.4 | 72.5 | 84.0 |
| 23 | 2,060 | 0.4 | 23.9 | 50.8 |

A deficit of 60 operations followed by 60 extra completions is consistent with a brief queue
and catch-up. The fixed schedule budgets one start every 0.5 ms. If a worker is late, the
latency includes waiting for its turn as well as dispatch and quorum acknowledgment. A timer
starting only at dispatch would omit that backlog and understate a stall (coordinated omission).
The aggregate trace cannot separate VM scheduling from replica delays. The tool reported no
JMX connection, so its GC counters cannot establish a cause for this spike.
