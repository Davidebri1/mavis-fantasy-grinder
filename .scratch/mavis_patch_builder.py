p = r"C:\Users\D\mavis-outlier\.scratch\mavis_build_doc.py"
s = open(p, encoding="utf-8").read()
old = "It is reproduced below."
new = "The image file travels with his message and is delivered alongside this document; it is not embedded here."
print("occurrences:", s.count(old))
s = s.replace(old, new)
open(p, "w", encoding="utf-8", newline="\n").write(s)