-- ai-generated: 100% - Codex derived the keys from the three reads and checked the bucket sizes on GH Archive.
CREATE KEYSPACE IF NOT EXISTS activity
  WITH replication = {'class': 'NetworkTopologyStrategy', 'replication_factor': 3};

-- Each access path retains the event fields, including nullable org outside the key.
-- buckets: 3
CREATE TABLE IF NOT EXISTS activity.events_by_repo (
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

-- buckets: 24
CREATE TABLE IF NOT EXISTS activity.events_by_actor (
  actor text,
  day date,
  bucket int,
  created_at timestamp,
  event_id bigint,
  repo text,
  type text,
  org text,
  PRIMARY KEY ((actor, day, bucket), created_at, event_id)
);

-- A ticket may enter two different phases at the same instant.
CREATE TABLE IF NOT EXISTS activity.events_by_ticket (
  ticket_id text,
  at timestamp,
  phase text,
  priority text,
  state text,
  PRIMARY KEY (ticket_id, at, phase)
);
