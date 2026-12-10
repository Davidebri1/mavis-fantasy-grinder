import sqlite3, json, os
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
cur = con.cursor()
sid = "mvs_49015331dd234e74ade0bb4f2da87830"
rows = cur.execute("select id, created_at_ms, data_json from local_runtime_message_rows where session_id=? and role='user' order by created_at_ms", (sid,)).fetchall()
out = r"C:\Users\D\mavis-outlier\.scratch\parent_user_msgs"
os.makedirs(out, exist_ok=True)
for i,(rid, ts, dj) in enumerate(rows):
    try:
        d = json.loads(dj)
    except Exception:
        d = {"raw": dj}
    txt = d.get("msg_content") or d.get("text") or ""
    atts = d.get("attachments") or []
    fn = os.path.join(out, "u%03d_%d.txt" % (i, ts))
    with open(fn, "w", encoding="utf-8") as f:
        f.write("ROLE user  ts=%s id=%s  attachments=%d\n" % (ts, rid, len(atts)))
        for a in atts:
            f.write("ATT: %s | %s\n" % (a.get("file_name"), a.get("file_path")))
        f.write("\n----CONTENT----\n")
        f.write(txt)
print("wrote", len(rows))
for i,(rid, ts, dj) in enumerate(rows):
    d = json.loads(dj)
    txt = d.get("msg_content") or ""
    print(i, ts, len(txt), "MOOT" if "moot" in txt else "", "SETTINGS" if "settings" in txt.lower() else "")
con.close()
