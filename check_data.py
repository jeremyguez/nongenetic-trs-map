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
bm09 = [r for r in records if r["paper"] == "Borgerhoff Mulder et al. (2009)"]
bm19 = [r for r in records if r["paper"] == "Borgerhoff Mulder et al. (2019)"]
assert len(bm09) == 11 and all(r["display_r"] is None for r in bm09)
assert len(bm19) == 12 and len({r["region"] for r in bm19}) == 12
for r in bm19:
    sons, daughters = r["corr"].replace("−", "-").splitlines()
    assert sons.startswith("Sons ") and daughters.startswith("Daughters ")
    assert max(float(line.split()[1]) for line in (sons, daughters)) == r["display_r"]

# Every displayed publication must have a unique external publication link.
source_text = (root / "sources.js").read_text(encoding="utf-8")
sources = json.loads(source_text.split("Object.freeze(", 1)[1].split(");", 1)[0])
assert set(sources) == {r["paper"] for r in records}
assert len(set(sources.values())) == len(sources)
assert all(url.startswith("https://doi.org/10.") for url in sources.values())
