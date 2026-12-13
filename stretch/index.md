<!-- ai-generated: 100% - Codex reproduced the view, inspected its key and measured the hot partition on the copy. -->
# What an actor index stores

A lookup by actor on the repository projection sounds cheaper than maintaining two tables.
I tested it in `activity_index_demo`, keeping the base table's columns, types, key and RF 3.
Only the demonstration keyspace disables tablets. With RF 3 in a single rack, a tablets keyspace
does not satisfy the rack condition for a conventional secondary index.

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, view_name, base_table_name FROM system_schema.views WHERE keyspace_name = 'activity_index_demo';"

 keyspace_name | view_name | base_table_name
---------------+-----------+-----------------


(0 rows)
$ docker compose -f ring/compose.yml exec -T n1 cqlsh < stretch/index.cql

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, view_name, base_table_name FROM system_schema.views WHERE keyspace_name = 'activity_index_demo';"

 keyspace_name       | view_name          | base_table_name
---------------------+--------------------+-----------------
 activity_index_demo | actor_lookup_index |  events_by_repo

(1 rows)
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT column_name, kind, position, type FROM system_schema.columns WHERE keyspace_name = 'activity_index_demo' AND table_name = 'actor_lookup_index';"

 column_name | kind          | position | type
-------------+---------------+----------+-----------
       actor | partition_key |        0 |      text
      bucket |    clustering |        3 |       int
  created_at |    clustering |        4 | timestamp
         day |    clustering |        2 |      date
    event_id |    clustering |        5 |    bigint
   idx_token |    clustering |        0 |    bigint
        repo |    clustering |        1 |      text

(7 rows)
$ sed 's/activity/activity_index_demo/g' db/model.yaml > data/index-model.yaml

$ ./itsmlab.sh load 7 --keyspace-from data/index-model.yaml --tables events_by_repo
activity_index_demo.events_by_repo: 66249 rows (the practice slice) in 6.9 s (repo, day, bucket, created_at, event_id, actor, org, type; bucket = event_id mod 3)
next: `itsmlab guardrails 7` flushes every node and shows what the database recorded
$ docker compose -f ring/compose.yml up -d --wait --wait-timeout 180 --remove-orphans
$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack
UN 172.28.70.11 39.64 MiB 256    ?    e57d50c7-cdf4-4850-b9d2-e233b731032a rack1
UN 172.28.70.12 35.90 MiB 256    ?    fa289bf0-54f8-4ff6-b5df-80737196fbd4 rack1
UN 172.28.70.13 35.88 MiB 256    ?    1b0caa2f-9285-4572-9570-b921e681572a rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless

$ ./itsmlab.sh guardrails 7 --keyspace activity_index_demo
guardrails 7: 3 nodes flushed (activity_index_demo) and read in 2 s; views read with their tables: activity_index_demo.actor_lookup_index
n1 (172.28.70.11): 1 record(s)
  activity_index_demo.actor_lookup_index     large_partitions  partition 'github-actions[bot]' 10792 rows 719810 bytes
n2 (172.28.70.12): 1 record(s)
  activity_index_demo.actor_lookup_index     large_partitions  partition 'github-actions[bot]' 10792 rows 719810 bytes
n3 (172.28.70.13): 1 record(s)
  activity_index_demo.actor_lookup_index     large_partitions  partition 'github-actions[bot]' 10792 rows 719810 bytes
convicted:     activity_index_demo.actor_lookup_index (a view of events_by_repo)
not convicted: activity_index_demo.events_by_repo
```

Creating `actor_lookup` added `actor_lookup_index` to `system_schema.views`. The catalog links
it directly to `events_by_repo`. Its partition key is now just `actor`. The token and all five
components of the original key follow as clustering columns. Consequently, changing the
repository, day or bucket distinguishes rows *within* a bot's index partition. It does nothing
to divide that partition.

The model YAML above redirects the same three-bucket load to the copy. This makes the bucket
count explicit because a draft-style load from a CQL file can inherit the AI draft's B = 1.
I returned to the three-node cluster before the final guardrail read because the CLI also
enumerated vector-store as a node while that override was active. Every replica reported 10,792
rows for the bot in the view while the three-bucket base copy stayed clear.
This is the failure mode avoided by the independent, bucketed `activity.events_by_actor` table.
The demonstration view exists only in this isolated experiment.
