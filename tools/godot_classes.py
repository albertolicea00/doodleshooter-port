"""Copy Godot's Java classes from the installed export templates.

Usage: python3 tools/godot_classes.py OUTPUT.jar

Without the templates it writes nothing and Gradle downloads the same library from Maven.
"""
import io
import os
import sys
import zipfile
from pathlib import Path

VERSION = "4.6.3.stable"
DATA_DIRS = (
    Path.home() / "Library/Application Support/Godot",
    Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "godot",
    Path(os.environ.get("APPDATA", "")) / "Godot",
)


def main() -> None:
    output = Path(sys.argv[1])
    for data_dir in DATA_DIRS:
        source = data_dir / "export_templates" / VERSION / "android_source.zip"
        if source.is_file():
            with zipfile.ZipFile(source) as template:
                aar = io.BytesIO(template.read("libs/release/godot-lib.template_release.aar"))
            output.parent.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(aar) as library:
                output.write_bytes(library.read("classes.jar"))
            return
    print("Godot export templates not found; Gradle will download the library instead.")


if __name__ == "__main__":
    main()
