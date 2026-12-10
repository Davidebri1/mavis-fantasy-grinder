
import os, sqlite3, json, glob, time
CONV = r"C:\Users\D\.gemini\antigravity\conversations"
out = {}
def ro(p):
    return sqlite3.connect("file:" + p.replace("\\","/") + "?mode=ro", uri=True)

files = sorted(glob.glob(os.path.join(CONV, "*.db")), key=lambda p: -os.path.getsize(p))
out["db_count"] = len(files)
out["db_total_bytes"] = sum(os.path.getsize(p) for p in files)
out["wal_files"] = len(glob.glob(os.path.join(CONV,"*.db-wal")))
out["wal_bytes"] = sum(os.path.getsize(p) for p in glob.glob(os.path.join(CONV,"*.db-wal")))
out["shm_bytes"] = sum(os.path.getsize(p) for p in glob.glob(os.path.join(CONV,"*.db-shm")))
out["bak_bytes"] = sum(os.path.getsize(p) for p in glob.glob(os.path.join(CONV,"*.bak")))

# deep dive the largest
big = files[0]
out["largest_db"] = {"name": os.path.basename(big), "bytes": os.path.getsize(big)}
con = ro(big)
cur = con.cursor()
tables = [r[0] for r in cur.execute("select name from sqlite_master where type='table' order by name")]
out["largest_db"]["tables"] = []
for t in tables:
    try:
        n = cur.execute('select count(*) from "%s"' % t).fetchone()[0]
    except Exception as e:
        n = "err"
    cols = []
    try:
        cols = [(r[1], r[2]) for r in cur.execute('PRAGMA table_info("%s")' % t)]
    except Exception:
        pass
    out["largest_db"]["tables"].append({"table": t, "rows": n, "cols": cols})
con.close()

# sample a row from the biggest table-ish to show payload
con = ro(big)
cur = con.cursor()
sample = {}
for t in tables:
    try:
        cols = [r[1] for r in cur.execute('PRAGMA table_info("%s")' % t)]
        row = cur.execute('select * from "%s" limit 1' % t).fetchone()
        if row is not None:
            s = []
            for c, v in zip(cols, row):
                sv = str(v)
                s.append({"col": c, "type": type(v).__name__, "len": len(sv), "preview": sv[:160]})
            sample[t] = s
    except Exception as e:
        sample[t] = "err: %s" % e
out["largest_db"]["sample_rows"] = sample
con.close()

# aggregate row counts across all dbs (sample tables only, fast)
agg = {}
t0=time.time()
for p in files:
    try:
        con = ro(p); cur = con.cursor()
        ts = [r[0] for r in cur.execute("select name from sqlite_master where type='table'")]
        for t in ts:
            try:
                n = cur.execute('select count(*) from "%s"' % t).fetchone()[0]
            except Exception:
                continue
            a = agg.setdefault(t, {"dbs":0,"rows":0,"bytes":0})
            a["dbs"] += 1; a["rows"] += n
        con.close()
    except Exception as e:
        agg.setdefault("__error__", {"dbs":0,"rows":0,"bytes":0})["dbs"] += 1
    if time.time()-t0 > 240: 
        break
out["aggregate_tables"] = dict(sorted(agg.items(), key=lambda kv: -kv[1]["rows"]))
out["scanned_dbs"] = len(files)
with open(r"C:\Users\D\mavis-outlier\docs\disk-audit\raw\antigravity-db-inspect.json","w",encoding="utf-8") as fh:
    json.dump(out, fh, indent=1)
print("done", time.time()-t0)
