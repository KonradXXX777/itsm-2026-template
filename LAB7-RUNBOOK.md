<!-- ai-generated: 100% - Codex documented the local runs and isolation between the experiments. -->
# Reproducing Lab 7

Run from the repository root with Docker Desktop running and at least 5 GB of VM memory.
The checker and the manual experiments each start three nodes. Run one cluster at a time.

## Full local assessment

```sh
docker pull ghcr.io/swasik/itsmlab:2026
./itsmlab.sh --version
./itsmlab.sh slice 7
python3 scripts/lab7_partition_stats.py
./itsmlab.sh verify 7 --json data/lab7-report.json
```

The recorded run used checker 0.8.8. The slice and report stay under ignored `data/`.
The full command builds svcdesk, creates its own cluster and reproduces the failure experiment.
It checks the stress transcript and the vector and shard evidence from the manual runs below.
A static preview with `--skip-ring` omits all live database tests.

## Manual model check

```sh
docker compose -f ring/compose.yml up -d --wait
docker compose -f ring/compose.yml exec -T n1 nodetool status
docker compose -f ring/compose.yml exec -T n1 cqlsh < db/schema.cql
./itsmlab.sh load 7
./itsmlab.sh guardrails 7 --keyspace activity
```

Start from empty lab volumes for each load. The AI draft is a separate negative control.
Run it in a fresh cqlsh session without a selected keyspace. See [EVIDENCE.md](EVIDENCE.md)
for the instructor control, ticket example, CAP commands and stress run. The two read
consistency levels share the exact same query. Wait for two DN before the reads and three UN
after recovery. Run the schema probe only once with the 90-second client timeout.

## Stretch experiments

1. **Vector search** uses [the vector override and ANN query](stretch/vector/transcript.md).
2. **Alternator** uses an isolated project. Bash, curl and jq are required. The request sequence
   writes interleaved ticket histories, fetches step 2 of SD-7, and reads SD-7 from step 2 in
   descending order. Expect resolved, then acknowledged. The last request removes the demo table.
   Save a new run under `data/` because table IDs and timestamps vary.
3. **Secondary index** uses the plain ring and [a separate keyspace](stretch/index.md).
4. **Shards** uses a [disposable three-node cluster](stretch/shards.md) with its own volumes.
   Stop the base ring first. Avoid reducing the shard count on a populated tablets node.

For Alternator, stop the base cluster and run the following in a subshell.

```sh
docker compose -f ring/compose.yml stop
(
  export RING_NET=172.28.72 RING_CQL_PORT=29042
  docker compose -p itsm-lab7-alternator -f ring/compose.yml -f stretch/alternator/compose.override.yml up -d --wait
  bash stretch/alternator/send.sh < stretch/alternator/requests.jsonl > data/alternator-replay.jsonl
  jq -s '.[6].Items' data/alternator-replay.jsonl
  docker compose -p itsm-lab7-alternator -f ring/compose.yml -f stretch/alternator/compose.override.yml down -v
)
```

The `down -v` commands remove that experiment's containers and data. For the base cluster,
`docker compose -f ring/compose.yml stop` retains data. Use
`docker compose -f ring/compose.yml down -v --remove-orphans` only when finished with all its data.
