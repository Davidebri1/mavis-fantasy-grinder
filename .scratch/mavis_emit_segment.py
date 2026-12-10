
import json, sys, sqlite3
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
rows = con.execute("select data_json from local_runtime_message_rows where session_id=? and role='user' order by created_at_ms", ("mvs_49015331dd234e74ade0bb4f2da87830",)).fetchall()
START = "all these Home and ticker viewers are moot"
END = "i think edge fade blur will work. but use your skills to figure out how to do this."
for (dj,) in rows:
    d = json.loads(dj)
    c = d.get("msg_content") or ""
    if "ticker viewers" in c:
        sys.stdout.write(c[c.index(START): c.index(END)+len(END)])
        break
con.close()
