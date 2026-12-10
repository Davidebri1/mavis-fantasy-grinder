import sqlite3, json, sys
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
cur = con.cursor()
sid = "mvs_49015331dd234e74ade0bb4f2da87830"
rows = cur.execute("select id, created_at_ms, data_json from local_runtime_message_rows where session_id=? and role='user' order by created_at_ms", (sid,)).fetchall()
for i,(rid, ts, dj) in enumerate(rows):
    d = json.loads(dj)
    txt = d.get("msg_content") or ""
    atts = d.get("attachments") or []
    names = [a.get("file_name") for a in atts]
    flags = []
    if "moot" in txt: flags.append("MOOT")
    if "settings" in txt.lower(): flags.append("SETTINGS")
    if "Consensus" in txt: flags.append("CONSENSUS")
    print(i, ts, "len=%d" % len(txt), "atts=%d" % len(atts), ",".join(flags))
    if names:
        print("    files:", names)
con.close()
