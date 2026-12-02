"""Snapshot the R2 bucket over the Cloudflare REST API (ground truth)."""
import json, os, urllib.request, datetime

ACCOUNT = "2699adb1984283a8486bc169c8376a21"
BUCKET = "collider-themes"
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
TOKEN = os.environ.get("CLOUDFLARE_API_TOKEN")
if not TOKEN:
    raise SystemExit("CLOUDFLARE_API_TOKEN not set")

def list_objects():
    url = ("https://api.cloudflare.com/client/v4/accounts/%s/r2/buckets/%s/objects?per_page=1000" % (ACCOUNT, BUCKET))
    req = urllib.request.Request(url, headers={"Authorization": "Bearer " + TOKEN})
    with urllib.request.urlopen(req, timeout=90) as r:
        d = json.loads(r.read().decode())
    if not d.get("success"):
        raise SystemExit("list failed: " + json.dumps(d)[:300])
    return d["result"]

objs = list_objects()
plan = json.load(open(os.path.join(BASE, "r2plan-final.json"), encoding="utf-8"))
expected = {p["key"]: p["bytes"] for p in plan}
byKey = {o["key"]: int(o["size"]) for o in objs}
missing = [k for k in expected if k not in byKey]
unexpected = [k for k in byKey if k not in expected]
mismatch = [{"key": k, "expected": expected[k], "actual": byKey[k]} for k in expected if k in byKey and expected[k] != byKey[k]]
out = {
  "verifiedAt": datetime.datetime.now(datetime.timezone.utc).isoformat(),
  "bucket": BUCKET,
  "objectCount": len(byKey),
  "totalBytes": sum(byKey.values()),
  "byKey": byKey,
  "expectedCount": len(expected),
  "missing": missing,
  "unexpected": unexpected,
  "sizeMismatch": mismatch,
  "allExpectedPresent": not missing,
  "noUnexpectedKeys": not unexpected,
  "sizesMatch": not mismatch,
}
json.dump(out, open(os.path.join(BASE, "r2-verify.json"), "w", encoding="utf-8"), indent=1)
print(json.dumps({k: v for k, v in out.items() if k != "byKey"}, indent=1))
