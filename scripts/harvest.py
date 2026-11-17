import json, re, sys, time, urllib.parse, urllib.request, os

JOURNALS = [
    ("Acta Mathematica", "acta", ["0001-5962"]),
    ("Annals of Mathematics", "annals", ["0003-486X"]),
    ("Inventiones Mathematicae", "inventiones", ["0020-9910"]),
    ("Publications Mathematiques de l'IHES", "pmihes", ["0073-8301"]),
    ("Duke Mathematical Journal", "duke", ["0012-7094"]),
    ("Advances in Mathematics", "aim", ["0001-8708"]),
]
FROM_DATE = "2016-11-15"
MAILTO = "mathcorpus@example.com"
BASE = "https://api.openalex.org/works"

ARXIV_ABS = re.compile(r'arxiv\.org/(?:abs|pdf)/([A-Za-z0-9.\-]+?)(?:v\d+)?(?:\.pdf)?/?(?:[?#].*)?$', re.I)
ARXIV_DOI = re.compile(r'10\.48550/arxiv\.([A-Za-z0-9.\-]+?)(?:v\d+)?$', re.I)


def get(url, tries=5):
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "math-corpus-harvest/1.0 (mailto:%s)" % MAILTO})
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)
        except Exception as e:
            if i == tries - 1:
                raise
            time.sleep(2 * (i + 1))


def norm_id(s):
    if not s:
        return None
    s = s.strip().strip('/')
    s = re.sub(r'^arxiv[:/]', '', s, flags=re.I)
    s = re.sub(r'v\d+$', '', s)
    return s or None


def find_arxiv(w):
    cands = []
    for loc in w.get("locations") or []:
        for key in ("landing_page_url", "pdf_url"):
            u = loc.get(key) or ""
            if "arxiv.org" in u:
                m = ARXIV_ABS.search(u)
                if m:
                    cands.append(m.group(1))
        d = loc.get("doi") or ""
        m = ARXIV_DOI.search(d) or ARXIV_DOI.search(loc.get("landing_page_url") or "")
        if m:
            cands.append(m.group(1))
    ids = [norm_id(c) for c in cands]
    ids = [i for i in ids if i and re.match(r'^(\d{4}\.\d{4,5}|[a-z\-]+(\.[A-Z]{2})?/\d{7})$', i)]
    return ids


def harvest():
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                            "works.jsonl")
    tmp_path = out_path + ".tmp"
    seen, total, with_arxiv = set(), 0, 0
    summary = {}
    # written to a temporary file and renamed at the end: the previous run's
    # harvest used to be truncated in place, so one failure mid-run destroyed it
    with open(tmp_path, "w", encoding="utf-8") as f:
        for name, key, issns in JOURNALS:
            cnt, arx = 0, 0
            page = 1
            while True:
                flt = ",".join("primary_location.source.issn:%s" % i for i in issns)
                url = "%s?filter=%s,from_publication_date:%s,type:article&per-page=200&page=%d&mailto=%s&select=id,doi,title,publication_date,type,locations,biblio,authorships,language,primary_location" % (
                    BASE, urllib.parse.quote(flt, safe=":,"), FROM_DATE, page, MAILTO)
                d = get(url)
                results = d.get("results", [])
                for w in results:
                    if w["id"] in seen:
                        continue
                    cnt += 1
                    seen.add(w["id"])
                    ids = find_arxiv(w)
                    rec = {
                        "journal": name,
                        "journal_key": key,
                        "openalex": w["id"],
                        "doi": w.get("doi"),
                        "title": (w.get("title") or "").strip(),
                        "date": w.get("publication_date"),
                        "volume": (w.get("biblio") or {}).get("volume"),
                        "issue": (w.get("biblio") or {}).get("issue"),
                        "first_page": (w.get("biblio") or {}).get("first_page"),
                        "last_page": (w.get("biblio") or {}).get("last_page"),
                        "authors": [a.get("author", {}).get("display_name") for a in (w.get("authorships") or [])],
                        "arxiv_id": ids[0] if ids else None,
                    }
                    if ids:
                        arx += 1
                    f.write(json.dumps(rec, ensure_ascii=False) + "\n")
                cursor = None
                if len(results) < 200:
                    break
                page += 1
                if page > 50:
                    break
                time.sleep(0.3)
            summary[key] = {"journal": name, "works": cnt, "with_arxiv": arx}
            print("%-42s works=%5d with_arxiv=%5d" % (name, cnt, arx), flush=True)
            total += cnt
            with_arxiv += arx
    print("TOTAL works=%d with_arxiv=%d" % (total, with_arxiv))
    if total == 0:
        # an empty answer (a filter change, a 200 with an error body) is not a
        # harvest: replacing works.jsonl with it would leave the corpus tools
        # with nothing to fetch and no way back
        os.remove(tmp_path)
        sys.exit("harvest returned no works: works.jsonl left unchanged")
    os.replace(tmp_path, out_path)
    summary_path = os.path.join(os.path.dirname(out_path),
                                "harvest_summary.json")
    with open(summary_path + ".tmp", "w", encoding="utf-8") as fh:
        json.dump(summary, fh, indent=2)
    os.replace(summary_path + ".tmp", summary_path)


if __name__ == "__main__":
    harvest()
