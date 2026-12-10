import sqlite3, json
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
cur = con.cursor()
rows = cur.execute("select data_json from local_runtime_message_rows where session_id=? and role='user' order by created_at_ms", ("mvs_49015331dd234e74ade0bb4f2da87830",)).fetchall()
d = json.loads(rows[55][0])
print("=== ATTACHMENTS ===")
for a in (d.get("attachments") or []):
    print(json.dumps(a, default=str))
print("=== CONTENT START ===")
print(d.get("msg_content") or "")
print("=== CONTENT END ===")
con.close()
