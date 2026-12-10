import sqlite3, json
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
cur = con.cursor()
rows = cur.execute("select id, session_id, role, created_at_ms, data_json from local_runtime_message_rows where data_json like '%ticker viewers%' or data_json like '%are moot%'").fetchall()
print("hits:", len(rows))
for r in rows:
    print("----", r[0], r[1], r[2], r[3])
    print(r[4][:6000])
con.close()
