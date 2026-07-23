from pathlib import Path
p = Path("/opt/esggo/prisma/schema.prisma")
text = p.read_text()
old = '  binaryTargets = ["linux-musl-arm64-openssl-3.0.x"]'
new = '  binaryTargets = ["linux-musl-arm64-openssl-3.0.x", "linux-arm64-openssl-3.0.x"]'
text = text.replace(old, new, 1)
p.write_text(text)
print("PATCHED")
