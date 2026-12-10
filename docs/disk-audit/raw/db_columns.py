
import sqlite3, os, json
CONV = r"C:\Users\D\.gemini\antigravity\conversations"
out = {}
for name in ["48726d87-9089-43fe-8885-361194f29c8e.db","aee2d74f-8a8c-4924-81fd-9e60bba4e276.db"]:
    p = os.path.join(CONV, name)
    con = sqlite3.connect("file:" + p.replace("\\","/") + "?mode=ro", uri=True)
    cur = con.cursor()
    tabs = {}
    for (t,) in cur.execute("select name from sqlite_master where type='table'").fetchall():
        cols = [r[1] for r in cur.execute('PRAGMA table_info("%s")' % t).fetchall()]
        n = 0; colbytes = {c: 0 for c in cols}; maxlen = 0
        for row in cur.execute('select * from "%s"' % t):
            n += 1
            for c, v in zip(cols, row):
                if isinstance(v, (bytes, str)):
                    L = len(v); colbytes[c] += L
                    if L > maxlen: maxlen = L
        tabs[t] = {"rows": n, "colbytes_MB": {c: round(v/1048576,2) for c,v in colbytes.items() if v>100000}, "max_blob": maxlen}
    out[name] = {"file_MB": round(os.path.getsize(p)/1048576,1), "tables": tabs}
    con.close()
print(json.dumps(out, indent=1)[:4000])
