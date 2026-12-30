#!/usr/bin/env python3
"""Verify frozen NLSCYA metadata; never read beyond CSV header or emit frequencies.
CDB is read only for reference headers and selected childhood value labels.
"""
from pathlib import Path, PurePosixPath
import argparse, csv, hashlib, io, json, re, zipfile, stat
H=Path(__file__).resolve().parent
REF=re.compile(r"^[A-Z]\d{5}\.\d{2}$")
CDB=re.compile(r"^([A-Z]\d{5}\.\d{2})\s+\[([^\]]+)\]\s+Survey Year:\s*(\S+)")
VALUE=re.compile(r"^\s*\d+\s+(-?\d+)\s+(.+?)\s*$")
def check(cond,msg):
    if not cond: raise ValueError(msg)
def tsv(path,header,rows):
    with path.open("w",encoding="utf-8",newline="") as f:
        w=csv.writer(f,delimiter="\t",lineterminator="\n")
        w.writerow(header); w.writerows(rows)
def sha256(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def members(z):
    result={}; names=set()
    for i in z.infolist():
        p=PurePosixPath(i.filename)
        check(not p.is_absolute() and ".." not in p.parts and "\\" not in i.filename and not re.match(r"^[A-Za-z]:",i.filename),"unsafe member")
        check(i.filename.casefold() not in names,"duplicate member")
        names.add(i.filename.casefold())
        check(not stat.S_ISLNK(i.external_attr>>16) and not (i.flag_bits&1),"unsafe encrypted or symlink")
        if not i.is_dir():
            e=p.suffix.lower(); check(e not in result,"duplicate extension")
            result[e]=i.filename
    for ext in (".sdf",".cdb",".csv"):check(ext in result,"missing metadata member "+ext)
    return result
def parse_sdf(z,member):
    out={}
    for b in z.open(member):
        s=b.decode("latin1").rstrip("\r\n"); r=s[:11].strip()
        if not REF.fullmatch(r):continue
        check(r not in out,"duplicate SDF ref "+r)
        out[r]={"year":s[11:17].strip(),"question":s[200:].strip(),"description":s[17:200].strip()}
    return out
def parse_cdb(z,member,selected):
    headers={}; vals={}; active=None
    for b in z.open(member):
        l=b.decode("latin1").rstrip("\r\n"); m=CDB.match(l)
        if m:
            active=m[1] if m[1] in selected else None
            if active:
                check(active not in headers,"duplicate CDB selected ref")
                headers[active]={"year":m[3],"question":m[2]}; vals[active]={}
            continue
        if active is not None:
            v=VALUE.match(l)
            if v:
                # The leading frequency is discarded; only code and label remain.
                code,label=v[1],v[2].upper().strip()
                # Selected items have small discrete domains; do not emit min/max/marginals.
                check(code not in vals[active],"duplicate value label "+active)
                vals[active][code]=label
    return headers,vals
def audit(archive,outdir,contract):
    p=Path(archive); d=Path(outdir); c=contract
    check(p.is_file() and not p.is_symlink(),"archive missing or unsafe")
    check(p.name==c["archive"]["basename"],"unexpected source basename")
    check(p.stat().st_size==c["archive"]["size_bytes"],"size mismatch")
    digest=sha256(p);check(digest==c["archive"]["sha256"],"archive hash mismatch")
    check(not d.exists(),"output directory exists")
    selected={}
    for group in c["scopes"]:
        check(len(group["refs"])==len(group["years"]),"invalid contract")
        for r,y in zip(group["refs"],group["years"]):
            check(r not in selected,"duplicate contract ref")
            selected[r]=(group,y)
    with zipfile.ZipFile(p) as z:
        mm=members(z); md=parse_sdf(z,mm[".sdf"])
        expected=c["archive"]["expected_metadata_columns"]
        check(len(md)==expected,"SDF count mismatch")
        with z.open(mm[".csv"]) as f:
            # One physical line, known exact file; no respondent record is consumed by application.
            h=next(csv.reader([f.readline().decode("ascii")]))
        check(len(h)==len(set(h))==expected,"CSV header count")
        check(set(h)=={r.replace(".","") for r in md},"CSV/SDF reference mismatch")
        headers,values=parse_cdb(z,mm[".cdb"],selected)
        check(set(headers)==set(selected),"CDB selected references missing")
        rows=[]; label_rows=[]
        for r,(g,y) in selected.items():
            m=md[r]; h=headers[r]
            check(m["year"]==h["year"]==str(y) and m["question"]==h["question"],"CDB/SDF year/name mismatch "+r)
            check(re.search(g["description_regex"],m["description"],re.I),"description mismatch "+r)
            observed=values[r]; expected=g["codes"]
            if expected is not None:
                invalid=c["explicit_invalid_nonnegative"].get(g["family"],{}).get(str(y),{})
                check(observed=={**expected,**invalid},"value-label mismatch "+r+": "+str(observed))
            else: invalid={}
            status="VERIFIED_LABELS" if expected is not None else "LABELS_REVIEW_ONLY"
            rows.append([g["family"],g["role"],y,r,m["question"],m["description"],status])
            for code,label in sorted(observed.items(),key=lambda x:int(x[0])):
                classification=("INVALID_MULTIPLE" if code in invalid else "EXPECTED_VALID" if expected is not None and code in expected else "REVIEW_ONLY")
                label_rows.append([g["family"],y,r,code,label,classification])
        support=[]
        def one(year,q):
            a=[(r,m) for r,m in md.items() if m["year"]==str(year) and m["question"]==q]
            check(len(a)==1,"missing/nonunique metadata "+str(year)+" "+q)
            return a[0]
        for q in c["identifier_questions"]:
            r,m=one("XRND",q);support.append(["XRND",q,r,m["description"]])
        for y in c["baseline_years"]:
            for f in c["required_baseline_question_families"]:
                r,m=one(y,f+str(y));support.append([y,f+str(y),r,m["description"]])
        roster=[]
        for y in c["later_years"]:
            for q in ("AGEINT"+str(y),"YAINTV"+str(y),"NUMCURJOBS"+str(y)[-2:]):
                r,m=one(y,q);support.append([y,q,r,m["description"]])
            row=[y]
            for f in c["outcome_families"]:
                hits=[(r,m) for r,m in md.items() if m["year"]==str(y) and re.fullmatch(re.escape(f)+r"\.\d{2}",m["question"])]
                check(hits,"empty family "+str(y)+" "+f)
                slots=[int(m["question"].split(".")[-1]) for r,m in hits]
                check(len(set(slots))==len(slots),"nonunique roster slot")
                row.extend([len(slots),",".join(map(str,sorted(slots)))])
            roster.append(row)
    check(sha256(p)==digest,"archive changed while reading")
    d.mkdir(parents=True)
    tsv(d/"childhood-item-map.tsv",["family","role","year","ref","question","description","label_status"],rows)
    tsv(d/"childhood-value-labels.tsv",["family","year","ref","code","label","classification"],label_rows)
    tsv(d/"support-field-map.tsv",["year","question","ref","description"],support)
    tsv(d/"outcome-roster-metadata.tsv",["year"]+[x for f in c["outcome_families"] for x in (f+"_slots",f+"_slot_ids")],roster)
    receipt={"status":"METADATA_QUALIFIED_ONLY","archive_sha256":digest,"archive_bytes":p.stat().st_size,
             "csv_sdf_metadata_concordance":len(md),"childhood_refs_checked":len(rows),
             "childhood_value_labels_checked":sum(r[-1]!="REVIEW_ONLY" for r in label_rows),
             "childhood_review_only_value_labels":sum(r[-1]=="REVIEW_ONLY" for r in label_rows),
             "support_fields_located":len(support),"outcome_waves_with_metadata":len(roster),
             "respondent_records_read":0,"outcome_frequencies_exported":0,"models_fit":0,"admitted_hypotheses":0,
             "note":"Historical archive identity check; no new whole-archive CRC (previous Paper V custody did CRC); header and selected metadata only."}
    (d/"receipt.json").write_text(json.dumps(receipt,indent=2,sort_keys=True)+"\n")
    print(json.dumps(receipt,indent=2,sort_keys=True))
    return receipt
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("archive",type=Path);p.add_argument("outdir",type=Path)
    p.add_argument("--contract",type=Path,default=H/"metadata_contract.json")
    a=p.parse_args()
    audit(a.archive,a.outdir,json.loads(a.contract.read_text()))
