import sqlite3, json, sys, re
paths = [
 r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite",
 r"C:\Users\D\.minimax\bunny\data\bunny.sqlite",
]
for p in paths:
    print("=== ", p)
    try:
        con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
        cur = con.cursor()
        rows = cur.execute("select name, type from sqlite_master where type in ('table','view')").fetchall()
        for n,t in rows:
            try:
                cnt = cur.execute('select count(*) from "%s"' % n).fetchone()[0]
            except Exception as e:
                cnt = "ERR"
            print("  ", t, n, cnt)
        con.close()
    except Exception as e:
        print("  ERROR", e)
