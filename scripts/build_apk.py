#!/usr/bin/env python3
"""
Portable reproducible Android APK builder for LGMP.
Requirements: Android SDK build-tools (`smali`, `aapt`, `zipalign`, `apksigner`, `keytool`) and `android.jar` / `framework-res.apk`.
"""
import os
import shutil
import subprocess
import tempfile
import zipfile

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
WEB_HTML = os.path.join(REPO_ROOT, "web", "liquid_glass_music_player.html")
ANDROID_DIR = os.path.join(REPO_ROOT, "android")
OUT_APK = os.path.join(REPO_ROOT, "releases", "LGMP.apk")


def find_framework_jar() -> str:
    env_jar = os.environ.get("ANDROID_JAR")
    if env_jar and os.path.exists(env_jar):
        return env_jar
    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT") or ""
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
        subprocess.run([
            "keytool", "-genkeypair", "-v",
            "-keystore", ks_path,
            "-alias", alias,
            "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000",
            "-storepass", password, "-keypass", password,
            "-dname", "CN=LGMP, OU=Mobile, O=LGMP, L=Local, S=Local, C=CN",
        ], check=True)
    return ks_path, alias, password


def build():
    shutil.copy2(WEB_HTML, os.path.join(ANDROID_DIR, "assets", "index.html"))
    fw_jar = find_framework_jar()

    with tempfile.TemporaryDirectory(prefix="lgmp_build_") as tmp:
        dex_out = os.path.join(tmp, "classes.dex")
        res_apk = os.path.join(tmp, "res_only.apk")
        unsigned_apk = os.path.join(tmp, "unsigned.apk")
        aligned_apk = os.path.join(tmp, "aligned.apk")

        subprocess.run(["smali", "assemble", os.path.join(ANDROID_DIR, "smali"), "-o", dex_out], check=True)
        subprocess.run([
            "aapt", "package", "-f",
            "-M", os.path.join(ANDROID_DIR, "AndroidManifest.xml"),
            "-S", os.path.join(ANDROID_DIR, "res"),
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

        subprocess.run(["zipalign", "-f", "-p", "4", unsigned_apk, aligned_apk], check=True)
        ks_path, alias, password = ensure_keystore()
        os.makedirs(os.path.dirname(OUT_APK), exist_ok=True)
        subprocess.run([
            "apksigner", "sign",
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
        subprocess.run(["apksigner", "verify", "--verbose", OUT_APK], check=True)
        print("Built and verified:", OUT_APK, f"({os.path.getsize(OUT_APK)} bytes)")


if __name__ == "__main__":
    build()
