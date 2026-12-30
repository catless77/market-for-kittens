from pathlib import Path
import csv, io, json
root=Path(__file__).resolve().parents[1]
a=json.loads((root/"generated/public-audit.json").read_text())
lines=(root/"qualification/r-replay.log").read_text().splitlines()
start=next(i for i,s in enumerate(lines) if s.startswith("variable\t"))
r=list(csv.DictReader(io.StringIO("\n".join(lines[start:start+6])),delimiter="\t"))
assert len(r)==len(a["childhood_margins"])==5
cells=0
for x,y in zip(r,a["childhood_margins"]):
    assert x["variable"]==y["variable"]; cells+=1
    for rk,pk in (("valid","valid"),("invalid","invalid"),("residual","unlisted_residual"),("valid_pct","valid_pct"),("never_pct","never_pct_of_valid"),("sometimes_pct","sometimes_pct_of_valid"),("often_pct","often_pct_of_valid")):
        assert float(x[rk])==float(y[pk]),(rk,x,y);cells+=1
s=next(s for s in lines if s.startswith("age30,34,38 nonmissing text inputs:"))
assert list(map(int,s.split(":")[1].split()))==[x["nonmissing_text_lines"] for x in a["occupational_text_input"]];cells+=3
s=next(s for s in lines if s.startswith("ideal planning core clusters:"))
assert int(s.split(":")[1])==a["planning"]["expected_core_clusters_for_93_validation"];cells+=1
s=next(s for s in lines if s.startswith("ideal scenario percentage:"))
assert float(s.split(":")[1])==a["planning"]["hypothetical_rate_pct_if_one_usable_person_per_age30_text_line"];cells+=1
print(f"PYTHON_R_AGREEMENT_PASS {cells} aggregate cells; no respondent data")
