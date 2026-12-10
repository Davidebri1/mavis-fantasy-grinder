
import sqlite3, glob, os, shutil, tempfile
base = r"C:\Users\D\AppData\Local\Google\Chrome\User Data"
for prof in sorted(os.listdir(base)):
    p = os.path.join(base, prof, "Network", "Cookies")
    if not os.path.exists(p): continue
    tmp = os.path.join(tempfile.gettempdir(), "ck_%s.db" % prof.replace(' ','_'))
    try:
        shutil.copy2(p, tmp)
        con = sqlite3.connect(tmp)
        cur = con.cursor()
        cur.execute("select host_key,name,is_persistent from cookies where host_key like '%google.com' and name in ('SID','SAPISID','__Secure-1PSID','__Secure-3PSID','SSID','HSID','OSID')")
        rows = cur.fetchall()
        cur.execute("select count(*) from cookies where host_key like '%google%'")
        total = cur.fetchone()[0]
        print(prof, "| google_rows=%d" % total, "| session:", [r[0]+"/"+r[1] for r in rows][:8])
        con.close()
    except Exception as e:
        print(prof, "| ERR", e)
