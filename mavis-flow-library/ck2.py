
import sqlite3, os, shutil, tempfile, datetime
base = r"C:\Users\D\AppData\Local\Google\Chrome\User Data"
for prof in ["Profile 6","Profile 1"]:
    p = os.path.join(base, prof, "Network", "Cookies")
    tmp = os.path.join(tempfile.gettempdir(), "ck2_%s.db" % prof.replace(' ','_'))
    shutil.copy2(p, tmp)
    con = sqlite3.connect(tmp); cur = con.cursor()
    cur.execute("select host_key,name,expires_utc,length(encrypted_value),hex(substr(encrypted_value,1,3)) from cookies where host_key='.google.com' and name in ('SID','SAPISID','__Secure-1PSID')")
    for host,name,exp,ln,pref in cur.fetchall():
        # webkit epoch
        if exp:
            dt = datetime.datetime(1601,1,1) + datetime.timedelta(microseconds=exp)
        else:
            dt = 'session'
        print(prof, host, name, "expires=%s" % dt, "len=%s" % ln, "prefix=%s" % pref)
    con.close()
