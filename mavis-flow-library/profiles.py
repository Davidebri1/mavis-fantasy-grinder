
import json, os
base = r"C:\Users\D\AppData\Local\Google\Chrome\User Data"
for prof in sorted(os.listdir(base)):
    p = os.path.join(base, prof, "Preferences")
    if not os.path.exists(p): continue
    try:
        j = json.load(open(p, encoding="utf-8"))
    except Exception as e:
        print(prof, "ERR", e); continue
    emails = [a.get("email") for a in (j.get("account_info") or [])]
    name = (j.get("profile") or {}).get("name")
    print(prof, "|", name, "|", emails)
