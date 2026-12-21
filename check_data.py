"""Compare the JSON served by the map and its CSV export."""
from pathlib import Path
import csv
import json

root = Path(__file__).resolve().parent
records = json.loads((root / "data.json").read_text(encoding="utf-8"))
with (root / "data.csv").open(encoding="utf-8", newline="") as stream:
    rows = list(csv.DictReader(stream))
assert len(records) == len(rows) == len({r["ID"] for r in records})
for rec, row in zip(records, rows):
    assert row == {k: "" if v is None else str(v) for k, v in rec.items()}, rec["ID"]
    r = rec["display_r"]
    assert -90 <= rec["lat"] <= 90 and -180 <= rec["lon"] <= 180
    if r is None:
        assert rec["strength"] == "other"
    else:
        assert -1 <= r <= 1
        assert rec["strength"] == ("low" if r < .1 else "moderate" if r <= .2 else "high")
dhs = [rec for rec in records if rec["paper"] == "Murphy (2012)"]
assert len(dhs) == len({r["region"] for r in dhs}) == 46
assert sum(int(r["sampleSize"].split()[0].replace(",", "")) for r in dhs) == 92898
assert sum(r["ever_married_only"] == "Yes" for r in dhs) == 5
assert all(r["display_r"] == r["r_total"] for r in dhs)
print(len(records), "records from", len({r["paper"] for r in records}), "publications")
