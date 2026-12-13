"""Build the Fantasy Grounds extension and token module from project files."""

from argparse import ArgumentParser
from hashlib import sha256
from pathlib import Path
from xml.etree import ElementTree
from zipfile import ZipFile, ZipInfo


ROOT = Path(__file__).resolve().parent
RUNTIME_SUFFIXES = {".lua", ".png", ".xml"}


def runtime_files():
    files = {"extension.xml", "LICENSE"}
    for folder in ("campaign", "graphics", "scripts"):
        files.update(
            path.relative_to(ROOT).as_posix()
            for path in (ROOT / folder).rglob("*")
            if path.is_file() and path.suffix in RUNTIME_SUFFIXES
        )
    return sorted(files)


def validate_manifest(files, expected_tag):
    manifest = ElementTree.parse(ROOT / "extension.xml").getroot()
    version = manifest.findtext("properties/version")
    if not version or (expected_tag and expected_tag != f"v{version}"):
        raise ValueError(f"Release tag {expected_tag!r} does not match extension version {version!r}.")
    announcement = manifest.find("announcement")
    if announcement is None or announcement.get("text") != f"Quick Summon v{version} loaded.":
        raise ValueError("The load announcement must match the extension version.")

    for name in files:
        if name.endswith(".xml"):
            for element in ElementTree.parse(ROOT / name).iter():
                for attribute in ("file", "source"):
                    value = element.get(attribute)
                    if value and value not in files:
                        raise ValueError(f"{name} references a file missing from the package: {value}")
    return version


def write_archive(path, entries):
    staged = path.with_suffix(path.suffix + ".tmp")
    try:
        with ZipFile(staged, "w") as archive:
            for name, data in entries:
                info = ZipInfo(name)
                info.create_system = 3
                info.external_attr = 0o100644 << 16
                archive.writestr(info, data)
        with ZipFile(staged) as archive:
            failure = archive.testzip()
            if failure:
                raise RuntimeError(f"Invalid archive entry: {failure}")
        staged.replace(path)
    finally:
        staged.unlink(missing_ok=True)


def extension_entries(files):
    for name in files:
        archive_name = "LICENSE.txt" if name == "LICENSE" else name
        data = (ROOT / name).read_bytes()
        if name == "LICENSE" or Path(name).suffix in {".lua", ".xml"}:
            data = data.replace(b"\r\n", b"\n")
        yield archive_name, data


def token_entries():
    module = ElementTree.Element("root", version="4.1")
    ElementTree.SubElement(module, "name").text = "Quick Summon Tokens"
    ElementTree.SubElement(module, "ruleset").text = "5E"
    ElementTree.SubElement(module, "author").text = "Quick Summon"
    yield "definition.xml", ElementTree.tostring(module, encoding="utf-8", xml_declaration=True)
    yield "thumbnail.png", (ROOT / "art" / "branding" / "quick_summon.png").read_bytes()
    names = (
        "Spiritual_Weapon.png",
        "Steel_Defender.png",
        "Eldritch_Cannon.png",
        "Tentacle_of_the_Deeps.png",
        "Wildfire_Spirit.png",
        "Drake_Acid.png",
        "Drake_Cold.png",
        "Drake_Fire.png",
        "Drake_Lightning.png",
        "Drake_Poison.png",
    )
    for name in names:
        yield f"tokens/QuickSummon/{name}", (ROOT / "art" / name.lower()).read_bytes()


def build(output, expected_tag):
    files = runtime_files()
    version = validate_manifest(files, expected_tag)
    output.mkdir(parents=True, exist_ok=True)
    extension = output / "QuickSummon.ext"
    token_module = output / "QuickSummonTokens.mod"
    installer = output / "QuickSummon.zip"
    write_archive(extension, extension_entries(files))
    write_archive(token_module, token_entries())
    write_archive(installer, (
        (f"extensions/{extension.name}", extension.read_bytes()),
        (f"modules/{token_module.name}", token_module.read_bytes()),
    ))
    checksums = "".join(
        f"{sha256(asset.read_bytes()).hexdigest()}  {asset.name}\n"
        for asset in (extension, token_module, installer)
    )
    (output / "SHA256SUMS.txt").write_bytes(checksums.encode("ascii"))
    print(f"Built Quick Summon {version} in {output}")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "release")
    parser.add_argument("--tag", help="Verify that this Git tag matches the manifest version.")
    args = parser.parse_args()
    build(args.output, args.tag)
