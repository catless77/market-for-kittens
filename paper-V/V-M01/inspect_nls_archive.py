#!/usr/bin/env python3
"""Local-only, metadata-first custody inspection of a public NLS extract.

No archive member is extracted or executed. No respondent data rows are
written. A CSV first record is emitted only if every cell is an NLS reference
number; unknown/question-name headers are blocked pending manual review.
Candidate codebook matches are *not* an admitted variable dictionary.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import re
import stat
import sys
import zipfile

SOURCE = "https://nlsinfo.org/cohort-data/nlscya_all_1979-2020.zip"
REF = re.compile(r"[CYRZTS]\d{5}(?:\.\d{2}|\d{2})", re.I)
# The raw cohort release is expected to use C and Y. Other reference prefixes
# are recognized only as header syntax, not as evidence of NLSCYA identity.
CANDIDATE = re.compile(
    r"(?<![A-Z0-9_])(?:CPUBID|MPUBID|CASEID|"
    r"DIGIT(?:B|F|Z)?(?:19|20)\d{2}|CSAGE(?:19|20)\d{2}|"
    r"AGE(?:INT|DEC)(?:19|20)\d{2}|YAINTV(?:19|20)\d{2}|"
    r"CINTRV(?:19|20)\d{2}|HGC(?:19|20)\d{2}|HSTDEGREE(?:19|20)\d{2}|"
    r"JOB-HISTORY_(?:UID|CURRFLAG|START-DATE|STOP-DATE)(?:[.][0-9#]+)?(?:~[MY])?)"
    r"(?![A-Z0-9_])", re.I)
OTHER_CANDIDATE = re.compile(r"\b(?:OCCUPATION|PIAT|WAGE|HOURS|SAMPLE WEIGHT|YEAR OF BIRTH|DATE OF BIRTH|LABOR FORCE STATUS)\b", re.I)


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def checked_inventory(z: zipfile.ZipFile):
    seen = set()
    files = []
    for i in z.infolist():
        name = i.filename
        p = PurePosixPath(name)
        # Never normalize an unsafe filename into an otherwise accepted one.
        if (not name or p.is_absolute() or ".." in p.parts or "\\" in name
                or re.match(r"^[A-Za-z]:", name) or any(ord(c) < 32 or ord(c) == 127 for c in name)):
            raise ValueError("unsafe ZIP member name")
        normalized = str(p).casefold()
        if normalized in seen:
            raise ValueError("duplicate or case-colliding ZIP member")
        seen.add(normalized)
        mode = (i.external_attr >> 16) & 0xFFFF
        if stat.S_ISLNK(mode):
            raise ValueError("ZIP contains symbolic link")
        if i.flag_bits & 0x1:
            raise ValueError("ZIP contains encrypted member")
        if not i.is_dir():
            files.append(i)
    if not files:
        raise ValueError("empty archive")
    return files


def write_tsv(path: Path, header, rows):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t", lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)


def inspect(archive: Path, outdir: Path, check_crc: bool, fixture: bool):
    if not archive.is_file() or archive.is_symlink():
        raise FileNotFoundError("archive must be an existing regular local file")
    if outdir.exists() or outdir.is_symlink():
        raise ValueError("output directory already exists; choose a fresh one")
    sha = digest(archive)
    receipt = {"mode": "SYNTHETIC_FIXTURE_ONLY" if fixture else "LOCAL_DATA_METADATA_ONLY",
               "archive_basename": archive.name, "sha256": sha, "size_bytes": archive.stat().st_size,
               "declared_source_url": None if fixture else SOURCE,
               "source_authenticity": "NOT_VERIFIED_BY_HASH_ALONE", "microdata_rows_exported": 0,
               "clinical_or_career_eligibility_decisions": 0,
               "admission": "NOT_ADMITTED_CODEBOOK_REVIEW_AND_BLIND_COUNTS_REQUIRED"}
    with zipfile.ZipFile(archive) as z:
        files = checked_inventory(z)
        byext = {}
        for i in files:
            ext = PurePosixPath(i.filename).suffix.lower()
            byext.setdefault(ext, []).append(i)
        receipt["member_count"] = len(files)
        receipt["total_uncompressed_bytes"] = sum(i.file_size for i in files)
        receipt["extensions"] = {e: len(v) for e, v in sorted(byext.items())}
        if check_crc:
            bad = z.testzip()
            if bad is not None:
                raise ValueError("ZIP CRC verification failed")
            receipt["crc"] = "PASS_ALL_MEMBERS"
        else:
            receipt["crc"] = "NOT_RUN"
        # A lack of necessary files means incomplete custody, not successful admission.
        receipt["has_codebook"] = bool(byext.get(".cdb"))
        receipt["has_csv"] = bool(byext.get(".csv"))
        receipt["has_fixed_width_data"] = bool(byext.get(".dat"))
        receipt["has_import_spec"] = any(byext.get(e) for e in (".r", ".sas", ".sps", ".dct"))
        receipt["has_tagset"] = bool(byext.get(".nlscya") or byext.get(".childya"))
        receipt["required_structure_present"] = bool(receipt["has_codebook"] and (receipt["has_csv"] or (receipt["has_fixed_width_data"] and receipt["has_import_spec"])))
        # All structural validation above occurs before creating the report directory.
        outdir.mkdir(parents=False, mode=0o700)
        write_tsv(outdir / "members.tsv", ["member", "extension", "uncompressed_bytes", "compressed_bytes", "crc32"],
                  ((i.filename, PurePosixPath(i.filename).suffix.lower(), i.file_size, i.compress_size, f"{i.CRC:08x}") for i in files))
        header_counts = []
        rows = []
        for i in byext.get(".csv", []):
            try:
                with z.open(i) as raw:
                    with io.TextIOWrapper(raw, encoding="utf-8-sig", errors="strict", newline="") as t:
                        csv.field_size_limit(1024 * 1024)
                        first = next(csv.reader(t), [])
                clean = [x.strip() for x in first]
                # Refuse to treat a data record, question names or duplicate IDs as column metadata.
                is_reference_header = bool(clean and all(REF.fullmatch(x) for x in clean))
                normalized = [x.replace(".", "").upper() for x in clean] if is_reference_header else []
                if is_reference_header and len(set(normalized)) == len(normalized):
                    rows.extend((i.filename, j, x) for j, x in enumerate(normalized, 1))
                    status = "REFERENCE_HEADER_VERIFIED"
                else:
                    status = "HEADER_UNVERIFIED_NO_VALUES_EMITTED"
                header_counts.append((i.filename, status, len(clean)))
            except (UnicodeError, csv.Error, OSError):
                header_counts.append((i.filename, "HEADER_READ_FAILED_NO_VALUES_EMITTED", ""))
        write_tsv(outdir / "header_status.tsv", ["member", "status", "field_count"], header_counts)
        write_tsv(outdir / "reference_headers.tsv", ["member", "column_index", "reference_id_normalized"], rows)
        # Scan codebook headers and generated import specs for *candidate identifiers* only.
        # Never emit free-text lines (files may be malformed or include data).
        matches = []
        for ext in (".cdb", ".r", ".sdf", ".sas", ".nlscya"):
            for i in byext.get(ext, []):
                with z.open(i) as raw:
                    with io.TextIOWrapper(raw, encoding="utf-8-sig", errors="replace") as t:
                        for line_no, line in enumerate(t, 1):
                            # Only exact label tokens or generic approved keywords; no arbitrary text.
                            keywords = set(m.group().upper() for m in CANDIDATE.finditer(line))
                            if ext in (".cdb", ".sdf"):
                                keywords.update(m.group().upper() for m in OTHER_CANDIDATE.finditer(line))
                            if not keywords:
                                continue
                            refs = sorted(set(m.group().replace(".", "").upper() for m in REF.finditer(line)))
                            for kw in sorted(keywords):
                                matches.append((i.filename, line_no, kw, ";".join(refs), "DISCOVERY_ONLY"))
        write_tsv(outdir / "candidate_metadata.tsv", ["member", "line_number", "candidate_token", "same_line_reference_ids", "status"], matches)
        receipt["verified_reference_headers"] = sum(1 for _, status, _ in header_counts if status == "REFERENCE_HEADER_VERIFIED")
        receipt["candidate_metadata_matches"] = len(matches)
        receipt["archive_hash_stable"] = digest(archive) == sha
        if not receipt["archive_hash_stable"]:
            raise ValueError("archive changed during inspection")
        (outdir / "archive_receipt.json").write_text(json.dumps(receipt, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    return receipt


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("archive", type=Path)
    ap.add_argument("outdir", type=Path)
    ap.add_argument("--crc", action="store_true", help="stream and verify CRC of every ZIP member (potentially expensive)")
    ap.add_argument("--fixture", action="store_true", help="label results as synthetic tests, not empirical admission")
    args = ap.parse_args()
    try:
        receipt = inspect(args.archive, args.outdir, args.crc, args.fixture)
    except (OSError, ValueError, zipfile.BadZipFile, RuntimeError) as e:
        print(f"REFUSE: {type(e).__name__}: {e}", file=sys.stderr)
        return 2
    print(json.dumps({"status": receipt["admission"], "sha256": receipt["sha256"],
                      "member_count": receipt["member_count"], "structure": receipt["required_structure_present"],
                      "microdata_rows_exported": 0, "mode": receipt["mode"]}, sort_keys=True))
    return 0 if receipt["required_structure_present"] else 3


if __name__ == "__main__":
    sys.exit(main())
