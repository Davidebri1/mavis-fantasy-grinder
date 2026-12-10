
import sqlite3, json, sys, io
segfile = r"C:\Users\D\mavis-outlier\.scratch\segment.txt"
data = open(segfile, "rb").read()
try:
    text = data.decode("utf-8")
    enc = "utf-8"
except UnicodeDecodeError:
    text = data.decode("cp1252")
    enc = "cp1252"
text = text.lstrip("\ufeff")
p = r"C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite"
con = sqlite3.connect("file:%s?mode=ro" % p.replace("\\","/"), uri=True)
rows = con.execute("select data_json from local_runtime_message_rows where session_id=? and role='user' order by created_at_ms", ("mvs_49015331dd234e74ade0bb4f2da87830",)).fetchall()
START = "all these Home and ticker viewers are moot"
END = "i think edge fade blur will work. but use your skills to figure out how to do this."
truth = None
for (dj,) in rows:
    d = json.loads(dj)
    c = d.get("msg_content") or ""
    if "ticker viewers" in c:
        truth = c[c.index(START): c.index(END)+len(END)]
        break
con.close()
print("decoded as:", enc)
print("file chars:", len(text), "truth chars:", len(truth))
print("IDENTICAL:", text == truth)
if text != truth:
    for k in range(min(len(text), len(truth))):
        if text[k] != truth[k]:
            print("first diff at", k, repr(text[max(0,k-40):k+40]), "||", repr(truth[max(0,k-40):k+40]))
            break
    print("non-ascii in truth:", sorted(set(ch for ch in truth if ord(ch) > 127)))
open(segfile, "w", encoding="utf-8", newline="").write(truth)
print("rewrote segment.txt as utf-8, chars:", len(truth))
print("--- HEAD ---")
print(truth[:400])
print("--- TAIL ---")
print(truth[-400:])
