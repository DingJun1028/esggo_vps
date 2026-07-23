from pathlib import Path
p = Path("/opt/esggo/prisma/schema.prisma")
text = p.read_text()
old = "generator client {"
new = 'generator client {\n  binaryTargets = ["linux-musl-arm64-openssl-3.0.x"]'
if old in text:
    text = text.replace(old, new, 1)
    p.write_text(text)
    print("SCHEMA_PATCHED")
else:
    print("PATTERN_NOT_FOUND")
