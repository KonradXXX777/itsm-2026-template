<!-- ai-generated: 100% - Codex queried Lab 3 Prometheus against an isolated cluster and interpreted the labels. -->
# Counting shards with Prometheus

```sh
docker compose -f ring/compose.yml stop
export RING_NET=172.28.71 RING_CQL_PORT=19042
docker compose -p itsm-lab7-shards -f ring/compose.yml -f stretch/shards/compose.override.yml up -d --wait
```

[The override](shards/compose.override.yml) sets `--smp 2` only on n3. The other nodes inherit
`--smp 1`. Prometheus v3.15.0 scrapes all three endpoints every five seconds.

```promql
group by (instance, shard) (scylla_reactor_utilization)
```

```text
$ curl -fsSG http://127.0.0.1:9091/api/v1/query --data-urlencode 'query=up{job="scylla"}'
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"__name__":"up","instance":"n2:9180","job":"scylla"},"value":[1797196348.813,"1"]},{"metric":{"__name__":"up","instance":"n1:9180","job":"scylla"},"value":[1797196348.813,"1"]},{"metric":{"__name__":"up","instance":"n3:9180","job":"scylla"},"value":[1797196348.813,"1"]}]}}
$ curl -fsSG http://127.0.0.1:9091/api/v1/query --data-urlencode 'query=group by (instance, shard) (scylla_reactor_utilization)'
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"instance":"n2:9180","shard":"0"},"value":[1797196348.828,"1"]},{"metric":{"instance":"n1:9180","shard":"0"},"value":[1797196348.828,"1"]},{"metric":{"instance":"n3:9180","shard":"0"},"value":[1797196348.828,"1"]},{"metric":{"instance":"n3:9180","shard":"1"},"value":[1797196348.828,"1"]}]}}
$ curl -fsSG http://127.0.0.1:9091/api/v1/query --data-urlencode 'query=count by (instance) (group by (instance, shard) (scylla_reactor_utilization))'
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"instance":"n2:9180"},"value":[1797196348.843,"1"]},{"metric":{"instance":"n1:9180"},"value":[1797196348.843,"1"]},{"metric":{"instance":"n3:9180"},"value":[1797196348.843,"2"]}]}}
```

All three targets were up. The four series show shard 0 on n1 and n2, and shards 0 and 1 on n3.
The group operator returns 1 for each distinct label pair regardless of reactor activity.
Counting those pairs per instance gives 1, 1 and 2. Summing utilization instead would measure
work and could hide an idle shard. Doubling n3's shards leaves its total memory budget at 1 GiB.

The test used its own volumes since a tablets node can retain assignments to shard 1.
After the measurement I removed only the disposable project.

```sh
docker compose -p itsm-lab7-shards -f ring/compose.yml -f stretch/shards/compose.override.yml down -v
unset RING_NET RING_CQL_PORT
```
