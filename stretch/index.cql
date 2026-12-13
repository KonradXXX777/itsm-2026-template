-- ai-generated: 100% - Codex copied the repository table into a vnodes keyspace to test an actor index.
CREATE KEYSPACE IF NOT EXISTS activity_index_demo
  WITH replication = {'class': 'NetworkTopologyStrategy', 'replication_factor': 3}
  AND tablets = {'enabled': false};

-- buckets: 3
CREATE TABLE IF NOT EXISTS activity_index_demo.events_by_repo (
  repo text,
  day date,
  bucket int,
  created_at timestamp,
  event_id bigint,
  actor text,
  type text,
  org text,
  PRIMARY KEY ((repo, day, bucket), created_at, event_id)
);

CREATE INDEX IF NOT EXISTS actor_lookup ON activity_index_demo.events_by_repo (actor);
