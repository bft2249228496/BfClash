"""Create a Sparkle feed from an already signed BfClash update archive."""

import argparse
import base64
import plistlib
import re
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

SPARKLE = "http://www.andymatuschak.org/xml-namespaces/sparkle"
ET.register_namespace("sparkle", SPARKLE)


def make_feed(version: str, archive: Path, signature: str) -> str:
    match = re.fullmatch(r"([0-9]+\.[0-9]+\.[0-9]+(?:-beta\.[0-9]+)?)\+([1-9][0-9]*)", version)
    if match is None:
        raise ValueError("Expected a BfClash release version and build number")
    release, build = match.groups()
    if archive.name != f"BfClash-{release}-macos-arm64.zip":
        raise ValueError("The archive name must match the release and architecture")
    if len(base64.b64decode(signature, validate=True)) != 64:
        raise ValueError("Expected a Sparkle Ed25519 signature")
    beta = "-beta." in release
    bundle_name = "BfClash Beta" if beta else "BfClash"
    bundle_id = "com.bfclash.client.beta" if beta else "com.bfclash.client"
    with zipfile.ZipFile(archive) as update:
        metadata = plistlib.loads(update.read(f"{bundle_name}.app/Contents/Info.plist"))
    if (
        metadata.get("CFBundleIdentifier") != bundle_id
        or metadata.get("CFBundleVersion") != build
        or metadata.get("CFBundleShortVersionString") != release.split("-", 1)[0]
    ):
        raise ValueError("The archive does not match the update version and channel")
    size = archive.stat().st_size

    url = f"https://github.com/bft2249228496/BfClash/releases/download/v{release}/{archive.name}"
    rss = ET.Element("rss", version="2.0")
    channel = ET.SubElement(rss, "channel")
    ET.SubElement(channel, "title").text = "BfClash for macOS"
    item = ET.SubElement(channel, "item")
    ET.SubElement(item, "title").text = f"BfClash {release}"
    ET.SubElement(item, f"{{{SPARKLE}}}version").text = build
    ET.SubElement(item, f"{{{SPARKLE}}}shortVersionString").text = release
    ET.SubElement(item, f"{{{SPARKLE}}}minimumSystemVersion").text = "12.0"
    ET.SubElement(item, "enclosure", {
        "url": url,
        "length": str(size),
        "type": "application/octet-stream",
        f"{{{SPARKLE}}}edSignature": signature,
    })
    ET.indent(rss)
    return '<?xml version="1.0" encoding="utf-8"?>\n' + ET.tostring(rss, encoding="unicode") + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version")
    parser.add_argument("archive", type=Path)
    parser.add_argument("signature", help="Signature output by Sparkle sign_update -p")
    args = parser.parse_args()
    print(make_feed(args.version, args.archive, args.signature), end="")


if __name__ == "__main__":
    main()
