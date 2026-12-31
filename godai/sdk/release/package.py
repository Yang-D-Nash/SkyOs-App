"""Offline RC assembly from an explicit source allowlist and validated local artifacts."""
import hashlib
import io
from pathlib import Path
import sys
import zipfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
VERSION = "1.0.0-RC.1"
NAME = "GodaiSDK-" + VERSION


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def archive(path, files):
    with zipfile.ZipFile(path, "x") as z:
        for name, data in sorted(files.items()):
            item = zipfile.ZipInfo(NAME + "/" + name, (1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = 0o100644 << 16
            z.writestr(item, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)


def verify_aar(aar):
    with zipfile.ZipFile(aar) as z:
        require(z.testzip() is None, "corrupt AAR")
        manifest = ET.fromstring(z.read("AndroidManifest.xml"))
        require(manifest.get("package") == "de.skydown.godai.sdk", "namespace")
        require(all(node.tag == "uses-sdk" for node in manifest), "unexpected Android manifest")
        require(manifest.find("uses-sdk").get("{http://schemas.android.com/apk/res/android}minSdkVersion") == "26", "minSdk")
        require(not any(n.startswith(("assets/", "libs/")) for n in z.namelist()), "unexpected payload")
        libraries = {n for n in z.namelist() if n.endswith(".so")}
        require(libraries == {"jni/" + abi + "/libgodai_sdk_mobile.so" for abi in ("arm64-v8a", "x86_64")}, "wrong JNI payload")
        for library in libraries:
            data = z.read(library)
            require(data[:4] == b"\x7fELF" and b"Godai_generateNative" in data, "missing JNI entry")
        with zipfile.ZipFile(io.BytesIO(z.read("classes.jar"))) as classes:
            require(VERSION.encode() in classes.read("de/skydown/godai/sdk/Godai.class"), "wrong Android version")
            require(all(n.startswith("de/skydown/godai/sdk/") for n in classes.namelist() if n.endswith(".class")), "unexpected classes")


def main():
    if len(sys.argv) != 4:
        raise SystemExit("package.py <android-release.aar> <macOS libgodai_sdk.a> <new directory>")
    aar, mac, dest = map(Path, sys.argv[1:])
    verify_aar(aar)
    require(mac.read_bytes().startswith(b"!<arch>\n") and VERSION.encode() in mac.read_bytes(), "invalid macOS archive")
    files = {}
    for name in (ROOT / "release/source-files.txt").read_text().splitlines():
        p = ROOT / name
        require(p.is_file() and p.resolve() == p and ROOT in p.parents, "unsafe source path: " + name)
        require(p.suffix not in (".gguf",".onnx",".a",".so",".aar",".jar",".key",".p12"), "binary not allowed")
        data = p.read_bytes()
        if name == "research/results-090/inputs.sha256":
            data = b"".join(line.split(b"  ", 1)[0] + b"  After47.a\n" if line.endswith(b"/After47.a\n")
                            else line for line in data.splitlines(keepends=True))
        require(len(data) < 2_000_000 and b"\0" not in data, "unexpected file: " + name)
        require(not any(marker in data for marker in (b"/"+"Users/".encode(), b"/"+"Volumes/".encode())), "local path: " + name)
        files[name] = data
    for name in ("CMakeLists.txt", "include/godai/sdk.hpp", "apple/Godai.swift", "mobile/bridge.cpp",
                 "android/build.gradle.kts", "android/src/main/kotlin/de/skydown/godai/sdk/Godai.kt"):
        require(VERSION.encode() in files[name], "version drift: " + name)
    for line in files["checks/knowledge.sha256"].decode().splitlines():
        expected, name = line.split("  ", 1)
        require(digest(files[name]) == expected, "source revision drift: " + name)
    dest.mkdir()
    archive(dest / (NAME + "-Sources.zip"), files)
    (dest / (NAME + ".aar")).write_bytes(aar.read_bytes())
    headers = {n: b for n, b in files.items() if n.startswith("include/") or n in ("NOTICES.md","RELEASE.md")}
    archive(dest / (NAME + "-macOS-arm64.zip"), {**headers, "lib/libgodai_sdk.a": mac.read_bytes()})
    checksums = "".join(f"{digest(p.read_bytes())}  {p.name}\n" for p in sorted(dest.iterdir()))
    (dest / "SHA256SUMS").write_text(checksums)


if __name__ == "__main__":
    main()
