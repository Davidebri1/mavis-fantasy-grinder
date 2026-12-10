
import zlib, sys
p = r"C:\Users\D\.local\share\opencode\worktree\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac\parallel-openrouter-nvidia-nemotron-3-nano-omni-30b-a3b-reasoning-fre\collider\.git\objects\3d\753e52450e8e319bf7a341ce6119237e8efbc7"
d = zlib.decompressobj()
head = b""
total = 0
with open(p, "rb") as fh:
    while True:
        chunk = fh.read(1 << 20)
        if not chunk: break
        out = d.decompress(chunk, 1 << 20)
        if out:
            if not head: head = out[:400]
            total += len(out)
        if d.eof: break
print("decompressed_bytes_sampled:", total)
print("head_repr:", head[:400])
