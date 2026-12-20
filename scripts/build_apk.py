#!/usr/bin/env python3
"""
Cross-platform reproducible Android APK builder for LGMP (Windows / macOS / Linux).
Supports auto-discovering Android SDK build-tools (`aapt`, `zipalign`, `apksigner`),
JDK (`java`, `keytool`), and `smali` CLI or `SMALI_JAR` (`smali-*.jar`).
Optional env overrides:
  - ANDROID_SDK_ROOT / ANDROID_HOME / ANDROID_JAR
  - SMALI_JAR (path to fat smali-*.jar if `smali` CLI is not on PATH)
  - LGMP_PACKAGE_NAME (optional custom package name override at build time)
"""
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
WEB_HTML = os.path.join(REPO_ROOT, "web", "liquid_glass_music_player.html")
ANDROID_DIR = os.path.join(REPO_ROOT, "android")
OUT_APK = os.path.join(REPO_ROOT, "releases", "LGMP.apk")
IS_WIN = os.name == "nt"


def find_sdk_root() -> str:
    for env_key in ("ANDROID_SDK_ROOT", "ANDROID_HOME"):
        val = os.environ.get(env_key, "")
        if val and os.path.isdir(val):
            return val
    candidates = []
    if IS_WIN:
        local_app = os.environ.get("LOCALAPPDATA", "")
        if local_app:
            candidates.append(os.path.join(local_app, "Android", "Sdk"))
    else:
        home = os.path.expanduser("~")
        candidates.extend([
            os.path.join(home, "Library", "Android", "sdk"),
            os.path.join(home, "Android", "Sdk"),
            "/opt/android-sdk",
        ])
    for cand in candidates:
        if os.path.isdir(cand):
            return cand
    return ""


def find_java_tool(name: str) -> str:
    exe = f"{name}.exe" if IS_WIN else name
    on_path = shutil.which(name) or shutil.which(exe)
    if on_path:
        return on_path
    java_home = os.environ.get("JAVA_HOME", "")
    if java_home:
        cand = os.path.join(java_home, "bin", exe)
        if os.path.exists(cand):
            return cand
    if IS_WIN:
        for pattern in (r"C:\Program Files\Java\jdk*\bin", r"C:\Program Files\Eclipse Adoptium\jdk*\bin"):
            for d in sorted(glob.glob(pattern), reverse=True):
                cand = os.path.join(d, exe)
                if os.path.exists(cand):
                    return cand
    raise FileNotFoundError(f"Could not find `{name}`. Install JDK 11+ or set JAVA_HOME.")


def find_build_tool(name: str) -> str:
    exts = (".exe", ".bat", ".cmd", "") if IS_WIN else ("",)
    for ext in exts:
        hit = shutil.which(name + ext)
        if hit:
            return hit
    sdk = find_sdk_root()
    bt_root = os.path.join(sdk, "build-tools") if sdk else ""
    if bt_root and os.path.isdir(bt_root):
        for ver in sorted(os.listdir(bt_root), reverse=True):
            for ext in exts:
                cand = os.path.join(bt_root, ver, name + ext)
                if os.path.exists(cand):
                    return cand
    raise FileNotFoundError(f"Could not find Android SDK build-tool `{name}`. Set ANDROID_SDK_ROOT.")


def find_smali_cmd() -> list[str]:
    smali_bin = shutil.which("smali")
    if smali_bin:
        return [smali_bin]
    jar_candidates = []
    if os.environ.get("SMALI_JAR"):
        jar_candidates.append(os.environ["SMALI_JAR"])
    jar_candidates.extend(sorted(glob.glob(os.path.join(REPO_ROOT, "scripts", "smali*.jar")), reverse=True))
    jar_candidates.extend(sorted(glob.glob(os.path.join(REPO_ROOT, "tools", "smali*.jar")), reverse=True))
    for jar in jar_candidates:
        if jar and os.path.exists(jar):
            return [find_java_tool("java"), "-jar", jar]
    raise FileNotFoundError("Could not find `smali` CLI or `SMALI_JAR`. Set SMALI_JAR=/path/to/smali-2.5.2.jar.")


def find_framework_jar() -> str:
    env_jar = os.environ.get("ANDROID_JAR")
    if env_jar and os.path.exists(env_jar):
        return env_jar
    sdk = find_sdk_root()
    if sdk and os.path.isdir(os.path.join(sdk, "platforms")):
        plats = sorted(os.listdir(os.path.join(sdk, "platforms")), reverse=True)
        for p in plats:
            cand = os.path.join(sdk, "platforms", p, "android.jar")
            if os.path.exists(cand):
                return cand
    fallback = "/usr/share/android-framework-res/framework-res.apk"
    if os.path.exists(fallback):
        return fallback
    raise FileNotFoundError("Set ANDROID_JAR or ANDROID_SDK_ROOT to point to your Android SDK platform android.jar")


def ensure_keystore() -> tuple[str, str, str]:
    ks_path = os.environ.get("ANDROID_KEYSTORE_PATH") or os.path.join(ANDROID_DIR, "local-debug.keystore")
    alias = os.environ.get("ANDROID_KEY_ALIAS", "liquidglass")
    password = os.environ.get("ANDROID_KEY_PASS", "android123")
    if not os.path.exists(ks_path):
        keytool = find_java_tool("keytool")
        subprocess.run([
            keytool, "-genkeypair", "-v",
            "-keystore", ks_path,
            "-alias", alias,
            "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
            "-storepass", password, "-keypass", password,
            "-dname", "CN=LGMP, OU=Mobile, O=LGMP, L=Local, S=Local, C=CN",
        ], check=True)
    return ks_path, alias, password


def prepare_manifest(tmp_dir: str) -> str:
    src_manifest = os.path.join(ANDROID_DIR, "AndroidManifest.xml")
    custom_pkg = os.environ.get("LGMP_PACKAGE_NAME", "").strip()
    if not custom_pkg:
        return src_manifest
    if not re.match(r"^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$", custom_pkg):
        raise ValueError(f"Invalid LGMP_PACKAGE_NAME: {custom_pkg}")
    with open(src_manifest, "r", encoding="utf-8") as f:
        xml = f.read()
    xml = xml.replace('package="com.apple.android.music"', f'package="{custom_pkg}"')
    xml = xml.replace('android:authorities="com.apple.android.music.shizuku"', f'android:authorities="{custom_pkg}.shizuku"')
    out_manifest = os.path.join(tmp_dir, "AndroidManifest.xml")
    with open(out_manifest, "w", encoding="utf-8") as f:
        f.write(xml)
    return out_manifest


def build():
    os.makedirs(os.path.join(ANDROID_DIR, "assets"), exist_ok=True)
    shutil.copy2(WEB_HTML, os.path.join(ANDROID_DIR, "assets", "index.html"))
    fw_jar = find_framework_jar()
    smali_cmd = find_smali_cmd()
    aapt_bin = find_build_tool("aapt")
    zipalign_bin = find_build_tool("zipalign")
    apksigner_bin = find_build_tool("apksigner")

    with tempfile.TemporaryDirectory(prefix="lgmp_build_") as tmp:
        dex_out = os.path.join(tmp, "classes.dex")
        res_apk = os.path.join(tmp, "res_only.apk")
        unsigned_apk = os.path.join(tmp, "unsigned.apk")
        aligned_apk = os.path.join(tmp, "aligned.apk")
        manifest_path = prepare_manifest(tmp)
        res_dir = os.path.join(ANDROID_DIR, "res")
        if IS_WIN and not ANDROID_DIR.isascii():
            ascii_res = os.path.join(tmp, "res")
            shutil.copytree(res_dir, ascii_res)
            res_dir = ascii_res
            if manifest_path == os.path.join(ANDROID_DIR, "AndroidManifest.xml"):
                ascii_mf = os.path.join(tmp, "AndroidManifest.xml")
                shutil.copy2(manifest_path, ascii_mf)
                manifest_path = ascii_mf

        subprocess.run([*smali_cmd, "assemble", os.path.join(ANDROID_DIR, "smali"), "-o", dex_out], check=True)
        subprocess.run([
            aapt_bin, "package", "-f",
            "-M", manifest_path,
            "-S", res_dir,
            "-I", fw_jar,
            "-F", res_apk,
        ], check=True)

        with zipfile.ZipFile(res_apk, "r") as zin, zipfile.ZipFile(unsigned_apk, "w") as zout:
            for item in zin.infolist():
                data = zin.read(item.filename)
                if item.filename == "resources.arsc":
                    info = zipfile.ZipInfo("resources.arsc")
                    info.compress_type = zipfile.ZIP_STORED
                    zout.writestr(info, data)
                else:
                    zout.writestr(item, data)
            zout.write(dex_out, arcname="classes.dex", compress_type=zipfile.ZIP_DEFLATED)
            zout.write(
                os.path.join(ANDROID_DIR, "assets", "index.html"),
                arcname="assets/index.html",
                compress_type=zipfile.ZIP_DEFLATED,
            )

        subprocess.run([zipalign_bin, "-f", "-p", "4", unsigned_apk, aligned_apk], check=True)
        ks_path, alias, password = ensure_keystore()
        os.makedirs(os.path.dirname(OUT_APK), exist_ok=True)
        subprocess.run([
            apksigner_bin, "sign",
            "--ks", ks_path,
            "--ks-key-alias", alias,
            "--ks-pass", f"pass:{password}",
            "--key-pass", f"pass:{password}",
            "--v1-signing-enabled", "true",
            "--v2-signing-enabled", "true",
            "--v3-signing-enabled", "true",
            "--out", OUT_APK,
            aligned_apk,
        ], check=True)
        subprocess.run([apksigner_bin, "verify", "--verbose", OUT_APK], check=True)
        print("Built and verified:", OUT_APK, f"({os.path.getsize(OUT_APK)} bytes)")


if __name__ == "__main__":
    build()
