import json, os
base = r"C:\Users\D\.collider-bg-pipeline"
def load(p):
    return json.load(open(p, encoding="utf-8-sig"))

t = load(os.path.join(base,"collider-media","themes.json"))
print("=== themes.json ===")
for k in ["schema","updated","baseUrl","defaultSlug","generatedBy"]:
    print(k, "=", json.dumps(t.get(k))[:300])
th = t["themes"]
print("themes type:", type(th).__name__, "len:", len(th))
if isinstance(th, dict):
    k0 = list(th.keys())[0]
    print("sample key:", k0)
    print("sample val:", json.dumps(th[k0], indent=1)[:1500])
else:
    print("sample[0]:", json.dumps(th[0], indent=1)[:1500])
print("ambientTracks:", json.dumps(t.get("ambientTracks"))[:600])

print("\n=== README ===")
print(open(os.path.join(base,"collider-media","README.md"), encoding="utf-8-sig").read()[:2500])

print("\n=== sort-manifest ===")
sm = load(os.path.join(base,"curate","sort-manifest.json"))
print("type:", type(sm).__name__, "len:", len(sm))
if isinstance(sm, dict):
    ks=list(sm.keys()); print("keys:", ks[:10])
    print("sample:", json.dumps(sm[ks[0]], indent=1)[:1200])
else:
    print("sample[0]:", json.dumps(sm[0], indent=1)[:1200])
    print("sample[1]:", json.dumps(sm[1], indent=1)[:600])

print("\n=== scene-groups ===")
sg = load(os.path.join(base,"curate","scene-groups.json"))
print("type:", type(sg).__name__, "len:", len(sg))
if isinstance(sg, dict):
    ks=list(sg.keys()); print("keys:", ks[:10])
    print("sample:", json.dumps(sg[ks[0]], indent=1)[:900])
else:
    print("sample[0]:", json.dumps(sg[0], indent=1)[:900])
