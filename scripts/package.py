"""Build and verify the installation ZIP."""

import re
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
name = "seo-keyword-research"
front = (root / "SKILL.md").read_text().split("---", 2)[1]
match = re.search(r'(?m)^  version: "([0-9]+[.][0-9]+[.][0-9]+)"$', front)
if not match or f"name: {name}\n" not in front:
    sys.exit("Check the skill name and version in SKILL.md")
version = match.group(1)
if len(sys.argv) > 1 and sys.argv[1] != f"v{version}":
    sys.exit(f"Expected tag v{version}")
files = ["SKILL.md", "agents/openai.yaml"]
files += [f"references/{item}.md" for item in (
    "decisions", "discovery", "mcp-contract", "research-template",
    "signaldig-example", "trends", "website-config",
)]
out = root / "dist"
out.mkdir(exist_ok=True)
archive = out / f"{name}.zip"
payload = {}
for rel in files:
    source = root / rel
    if source.resolve() != source or not source.is_file():
        sys.exit(f"Missing or linked file: {rel}")
    payload[f"{name}/{rel}"] = source.read_bytes()
with ZipFile(archive, "w", ZIP_DEFLATED) as z:
    for path, data in payload.items():
        z.writestr(path, data)
with ZipFile(archive) as z:
    if z.testzip() or set(z.namelist()) != set(payload):
        sys.exit("Invalid ZIP")
print(f"{archive.name} v{version}, {len(payload)} files")
