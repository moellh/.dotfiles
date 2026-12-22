#!/usr/bin/env bash
# Packs this folder into a VSIX and installs it. Re-run after editing themes/*.json,
# then reload the VS Code window.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VSIX="/tmp/moellh-theme.vsix"

python3 - "$DIR" "$VSIX" <<'PY'
import json, os, sys, zipfile

src_dir, vsix_path = sys.argv[1], sys.argv[2]
pkg = json.load(open(os.path.join(src_dir, "package.json")))

content_types = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json"/>
  <Default Extension=".vsixmanifest" ContentType="text/xml"/>
</Types>
"""

manifest = f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="{pkg['name']}" Version="{pkg['version']}" Publisher="{pkg['publisher']}"/>
    <DisplayName>{pkg['displayName']}</DisplayName>
    <Description xml:space="preserve">{pkg['description']}</Description>
    <Categories>{','.join(pkg.get('categories', []))}</Categories>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
  </Assets>
</PackageManifest>
"""

files = ["package.json"] + [os.path.join("themes", f) for f in sorted(os.listdir(os.path.join(src_dir, "themes"))) if f.endswith(".json")]
with zipfile.ZipFile(vsix_path, "w", zipfile.ZIP_DEFLATED) as zf:
    zf.writestr("[Content_Types].xml", content_types)
    zf.writestr("extension.vsixmanifest", manifest)
    for f in files:
        zf.write(os.path.join(src_dir, f), f"extension/{f}")

print(f"Built {vsix_path} ({len(files)} files)")
PY

code --install-extension "$VSIX" --force
rm -f "$VSIX"
