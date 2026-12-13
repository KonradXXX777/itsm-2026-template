<!-- ai-generated: 100% - Codex ran the ANN lookup and checked the ranking against the hand-scored signals. -->
# Finding a runbook for a slow API

```sh
docker compose -f ring/compose.yml -f stretch/vector/compose.override.yml up -d --wait
```

[vector.cql](vector.cql) stores five hand-scored runbooks. The four coordinates represent
latency, HTTP errors, replication lag and disk pressure in that order. In this example the
API has high latency and some failures, while storage shows neither lag nor capacity pressure.
The query asks for the two closest signal profiles by cosine similarity.

```text
$ docker compose -f ring/compose.yml -f stretch/vector/compose.override.yml exec -T n1 curl -fsS http://vector-store:6080/api/v1/info
{"engine":"usearch-2.22.0","service":"vector-store","version":"1.11.0"}
$ docker compose -f ring/compose.yml -f stretch/vector/compose.override.yml exec -T n1 cqlsh < stretch/vector/vector.cql

Warnings :
Keyspace 'support' is not RF-rack-valid: the replication factor doesn't match the rack count in at least one datacenter. A rack failure may reduce availability. For more context, see: https://docs.scylladb.com/manual/stable/reference/glossary.html#term-RF-rack-valid-keyspace.

$ docker compose -f ring/compose.yml -f stretch/vector/compose.override.yml exec -T n1 curl -fsS http://vector-store:6080/api/v1/indexes
[{"keyspace":"support","index":"runbook_signals","options":{"type":"vector","dimensions":4,"maximum_node_connections":16,"construction_beam_width":128,"search_beam_width":64,"similarity_function":"COSINE","quantization":"F32"},"status":"SERVING","count":5,"build_progress":100.0}]
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT code, title FROM support.runbooks ORDER BY signals ANN OF [0.95, 0.6, 0.0, 0.0] LIMIT 2;"

 code  | title
-------+-----------------------------
 RB-05 | Drain an overloaded gateway
 RB-01 |     Restore a slow upstream

(2 rows)
```

I waited for the external index to report SERVING with all five rows. For this small dataset
the dot product divided by both norms gives 0.9867 for RB-05 and 0.9633 for RB-01.
The next closest is RB-02 at 0.6894. This verifies the returned pair for this query only.
An operator still needs to check gateway saturation and upstream timing before acting.

```sh
docker compose -f ring/compose.yml -f stretch/vector/compose.override.yml stop
```
