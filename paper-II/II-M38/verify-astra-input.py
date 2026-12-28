"""Verify extracted numerical witness data against the admitted reviewer source."""
import csv, hashlib, pathlib, re
p=pathlib.Path(__file__).resolve().parent
src=p/"reviewer-input"/"II-M34-referee-checks.R"
receipt=(p/"verification"/"astra-local-original-sha256.txt").read_text().splitlines()
assert hashlib.sha256(src.read_bytes()).hexdigest()==receipt[0].split()[0], "ASTRA_SOURCE_HASH"
block=re.search(r'plan <- read.table\(text="\n(.*?)\n",col.names',src.read_text(),re.S)
assert block
rows=[]
for line in block.group(1).splitlines():
    ctx,tree,path,col,mass=line.split()
    rows.append((ctx,tree,path,int(col),int(float(mass))))
with (p/"reviewer-input"/"astra-plan.csv").open(newline="") as f:
    got=[(v["context"],v["tree"],v["path"],int(v["column"]),int(v["mass_units"])) for v in csv.DictReader(f)]
assert rows==got, "ASTRA_PLAN_SOURCE"
print("PASS reviewer-plan extraction bound to admitted local source.")
