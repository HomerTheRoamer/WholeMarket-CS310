"""Create Flutter Firebase options from the Android app's Firebase config."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
config = ROOT / "android/app/google-services.json"
if not config.is_file():
    raise SystemExit("Download google-services.json from Firebase and put it in android/app/.")

data = json.loads(config.read_text())
project = data["project_info"]
client = next(
    (item for item in data["client"]
     if item["client_info"]["android_client_info"]["package_name"] == "com.example.wholemarket"),
    None,
)
if client is None:
    raise SystemExit("The Firebase Android package must be com.example.wholemarket.")

options = {
    "apiKey": client["api_key"][0]["current_key"],
    "appId": client["client_info"]["mobilesdk_app_id"],
    "messagingSenderId": project["project_number"],
    "projectId": project["project_id"],
}
if project.get("storage_bucket"):
    options["storageBucket"] = project["storage_bucket"]

# Firebase client identifiers are public app configuration, not admin credentials.
def dart_string(value):
    return json.dumps(str(value)).replace("$", r"\$")

fields = "\n".join(f"    {name}: {dart_string(value)}," for name, value in options.items())
output = ROOT / "lib/firebase_options.dart"
output.write_text(
    """import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('Firebase is configured for Android only.');
  }

  static const FirebaseOptions android = FirebaseOptions(
"""
    + fields
    + "\n  );\n}\n"
)
print("Generated lib/firebase_options.dart for Android.")
