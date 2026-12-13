-- ai-generated: 100% - Codex designed a runbook lookup and hand-scored four diagnostic signals.
CREATE KEYSPACE IF NOT EXISTS support
  WITH replication = {'class': 'NetworkTopologyStrategy', 'replication_factor': 3};

-- Axes in order: request latency, HTTP errors, replication lag, disk pressure.
CREATE TABLE IF NOT EXISTS support.runbooks (
  code text PRIMARY KEY,
  title text,
  signals vector<float, 4>
);

CREATE CUSTOM INDEX IF NOT EXISTS runbook_signals ON support.runbooks (signals)
  USING 'vector_index' WITH OPTIONS = {'similarity_function': 'COSINE'};

INSERT INTO support.runbooks (code, title, signals) VALUES ('RB-01', 'Restore a slow upstream', [1.0, 0.3, 0.0, 0.0]);
INSERT INTO support.runbooks (code, title, signals) VALUES ('RB-02', 'Roll back a failing API release', [0.2, 1.0, 0.0, 0.0]);
INSERT INTO support.runbooks (code, title, signals) VALUES ('RB-03', 'Resync a delayed replica', [0.3, 0.1, 1.0, 0.2]);
INSERT INTO support.runbooks (code, title, signals) VALUES ('RB-04', 'Recover space for compaction', [0.4, 0.1, 0.4, 1.0]);
INSERT INTO support.runbooks (code, title, signals) VALUES ('RB-05', 'Drain an overloaded gateway', [0.9, 0.8, 0.0, 0.0]);
