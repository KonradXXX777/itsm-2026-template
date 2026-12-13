# ai-generated: 100% - Codex reproduced bucket sizes and the cardinality of the draft keys without printing logins.
"""Run from the repository root after ./itsmlab.sh slice 7. Uses only the standard library."""

import gzip
import json
from collections import Counter
from pathlib import Path


def summarize(archive: Path) -> None:
    with gzip.open(archive, "rt", encoding="utf-8") as stream:
        events = [json.loads(line) for line in stream]
    print(f"events={len(events)}")
    for field, counts in (("actor", (12, 16, 24, 32)), ("repo", (1, 2, 3, 4))):
        top, total = Counter(e[field] for e in events).most_common(1)[0]
        # The draft clusters at minute precision. The UTC prefix includes the date and hour.
        keys = {(e[field], e["created_at"][:16]) for e in events}
        print(f"{field} busiest={total} draft_keys={len(keys)} collapsed={len(events) - len(keys)}")
        for size in counts:
            rows = Counter(
                (e[field], e["created_at"][:10], int(e["event_id"]) % size) for e in events
            )
            day = events[0]["created_at"][:10]  # D-05 keeps the entire slice in one UTC day.
            buckets = [rows[top, day, i] for i in range(size)]
            print(f"B={size} busiest_range={min(buckets)}..{max(buckets)} global_max={max(rows.values())}")


if __name__ == "__main__":
    summarize(Path("data/practice.jsonl.gz"))
