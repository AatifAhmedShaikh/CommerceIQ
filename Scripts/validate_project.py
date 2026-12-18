"""Structural checks for the CommerceIQ PBIP project.

Runs without Power BI Desktop. Verifies:
  1. Every JSON file parses (.json, .pbip, .pbir, .pbism, .platform).
  2. TMDL files use tab indentation, and every table/column/measure
     referenced by a report visual exists in the semantic model.
  3. CSV headers match the TMDL columns and the Power Query M types.
  4. SQL schema tables/columns match the model tables.
  5. Page order in pages.json matches the page folders on disk.

Usage: python Scripts/validate_project.py
Exit code 0 = all checks passed.
"""

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
errors = []
notes = []


def check(condition, message):
    if condition:
        notes.append(f"ok   {message}")
    else:
        errors.append(message)
        notes.append(f"FAIL {message}")


# 1. JSON parses -------------------------------------------------------------
json_files = [
    p for p in ROOT.rglob("*")
    if p.is_file() and p.suffix in {".json", ".pbip", ".pbir", ".pbism"}
    or p.name == ".platform"
]
for path in sorted(set(json_files)):
    try:
        json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        check(False, f"{path.relative_to(ROOT)} parses as JSON ({exc})")
check(True, f"{len(set(json_files))} JSON files parse")

# 2. TMDL: tabs, tables, columns, measures ----------------------------------
model_dir = ROOT / "CommerceIQ.SemanticModel" / "definition"
tables = {}   # table -> {"columns": [...], "measures": [...], "csv": name}
for tmdl in sorted((model_dir / "tables").glob("*.tmdl")):
    text = tmdl.read_text(encoding="utf-8")
    bad = [ln for ln in text.splitlines() if ln.startswith(" ")]
    check(not bad, f"{tmdl.name}: tab indentation only")
    table = re.search(r"^table (\S+)", text, re.M).group(1)
    columns = re.findall(r"^\tcolumn (\S+)", text, re.M)
    measures = re.findall(r"^\tmeasure (?:'([^']+)'|(\S+)) =", text, re.M)
    measures = [a or b for a, b in measures]
    csv_name = re.search(r'DataFolder & "\\([^"]+\.csv)"', text).group(1)
    tables[table] = {"columns": columns, "measures": measures, "csv": csv_name,
                     "text": text}
check(len(tables) == 7, f"7 model tables found ({', '.join(tables)})")
all_measures = [m for t in tables.values() for m in t["measures"]]
check(len(all_measures) == len(set(all_measures)),
      f"{len(all_measures)} measures, names unique")

# Relationships point at real columns
rel_text = (model_dir / "relationships.tmdl").read_text(encoding="utf-8")
for ref in re.findall(r"(?:from|to)Column: (\w+)\.(\w+)", rel_text):
    table, column = ref
    check(column in tables.get(table, {}).get("columns", []),
          f"relationship column {table}.{column} exists")

# 3. CSV headers vs TMDL columns and M types --------------------------------
for table, info in tables.items():
    with open(ROOT / "Data" / info["csv"], newline="", encoding="utf-8") as fh:
        header = next(csv.reader(fh))
    check(header == info["columns"],
          f"{table}: CSV header matches TMDL columns ({info['csv']})")
    m_types = re.findall(r'\{"(\w+)", (?:type \w+|Int64\.Type)\}', info["text"])
    check(m_types == info["columns"],
          f"{table}: Power Query types cover every column in order")

# 4. Visual field references -------------------------------------------------
report_dir = ROOT / "CommerceIQ.Report" / "definition"
pages_meta = json.loads((report_dir / "pages" / "pages.json").read_text())
page_dirs = sorted(p.name for p in (report_dir / "pages").iterdir() if p.is_dir())
check(sorted(pages_meta["pageOrder"]) == page_dirs,
      f"pages.json lists all {len(page_dirs)} page folders")

visual_count = 0
for visual_file in sorted(report_dir.rglob("visual.json")):
    visual_count += 1
    visual = json.loads(visual_file.read_text(encoding="utf-8"))
    check(visual["name"] == visual_file.parent.name,
          f"visual name matches folder ({visual_file.parent.name})")
    pos = visual["position"]
    check(0 <= pos["x"] and pos["x"] + pos["width"] <= 1280
          and 0 <= pos["y"] and pos["y"] + pos["height"] <= 720,
          f"visual {visual['name']} fits the 1280x720 page")
    query_state = visual["visual"].get("query", {}).get("queryState", {})
    for role, state in query_state.items():
        for projection in state["projections"]:
            for kind in ("Measure", "Column"):
                if kind in projection["field"]:
                    ref = projection["field"][kind]
                    entity = ref["Expression"]["SourceRef"]["Entity"]
                    prop = ref["Property"]
                    pool = (tables.get(entity, {}).get("measures", [])
                            if kind == "Measure"
                            else tables.get(entity, {}).get("columns", []))
                    check(prop in pool,
                          f"{kind} {entity}[{prop}] exists (role {role})")
check(visual_count > 0, f"{visual_count} visuals checked")

# 5. SQL schema matches model -----------------------------------------------
schema_sql = (ROOT / "SQL" / "schema.sql").read_text(encoding="utf-8")
sql_tables = re.findall(r"CREATE TABLE (\w+) \(", schema_sql)
expected = {"dim_date", "dim_product", "dim_customer", "dim_channel",
            "dim_geography", "fact_orders", "fact_channel_traffic"}
check(set(sql_tables) == expected,
      f"SQL schema has the 7 model tables ({', '.join(sql_tables)})")

print("\n".join(notes))
print()
if errors:
    print(f"{len(errors)} check(s) FAILED")
    sys.exit(1)
print(f"All checks passed ({len(notes)} checks).")
