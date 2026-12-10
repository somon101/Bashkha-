#!/usr/bin/env python3
"""Prepares the generated Android project for the reminders (local notifications with the sound notify.mp3).

Usage: android_reminders.py <project dir>   (the one with android/ and, after `flutter pub get`, .dart_tool/)

It fails loudly when an expected place in the generated files is not found, so a changed Flutter template is
noticed at once and not as a mysterious build error.
"""
import json
import shutil
import sys
import urllib.parse
from pathlib import Path

project = Path(sys.argv[1])
android = project / "android" / "app"


def fail(message):
    print(f"::error::{message}")
    sys.exit(1)


def replace_once(path, old, new, what):
    text = path.read_text()
    if old not in text:
        fail(f"{what}: '{old}' not found in {path}")
    path.write_text(text.replace(old, new, 1))


# 1. The manifest: exact alarms without a question to the person, a restart keeps the alarms, the plugin's receivers.
manifest = android / "src" / "main" / "AndroidManifest.xml"
text = manifest.read_text()
if "ScheduledNotificationReceiver" not in text:
    replace_once(
        manifest,
        "<application",
        '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n'
        '    <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>\n'
        "    <application",
        "manifest permissions",
    )
    replace_once(
        manifest,
        "</application>",
        '    <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
        '        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
        "            <intent-filter>\n"
        '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
        '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
        '                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>\n'
        '                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>\n'
        "            </intent-filter>\n"
        "        </receiver>\n"
        "    </application>",
        "manifest receivers",
    )

# 2. Gradle: the plugin needs "core library desugaring".
gradle = android / "build.gradle.kts"
text = gradle.read_text()
if "isCoreLibraryDesugaringEnabled" not in text:
    replace_once(gradle, "sourceCompatibility = JavaVersion.VERSION_17", "isCoreLibraryDesugaringEnabled = true\n        sourceCompatibility = JavaVersion.VERSION_17", "gradle compileOptions")
    gradle.write_text(gradle.read_text().rstrip() + '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n')

# 3. The sound: the same notify.mp3 as in the xid_profile package, as a raw resource (kept by the resource shrinker).
config = json.loads((project / ".dart_tool" / "package_config.json").read_text())
root = next((p["rootUri"] for p in config["packages"] if p["name"] == "xid_profile"), None)
if root is None:
    fail("xid_profile is not in package_config.json (run flutter pub get first)")
uri = urllib.parse.urlparse(root)
package = Path(urllib.parse.unquote(uri.path)) if uri.scheme == "file" else (project / ".dart_tool" / root).resolve()
sound = package / "assets" / "sounds" / "notify.mp3"
if not sound.exists():
    fail(f"notify.mp3 not found at {sound}")
raw = android / "src" / "main" / "res" / "raw"
raw.mkdir(parents=True, exist_ok=True)
shutil.copy(sound, raw / "notify.mp3")
(raw / "keep.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<resources xmlns:tools="http://schemas.android.com/tools"\n'
    '    tools:keep="@raw/notify,@mipmap/ic_launcher" />\n'
)
print("reminders: manifest, gradle and sound are ready")
