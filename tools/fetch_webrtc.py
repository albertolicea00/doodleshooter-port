#!/usr/bin/env python3
"""Install the official Godot WebRTC GDExtension used by online play.

The release archive is pinned by SHA-256 and only the libraries for exported
platforms are kept, under native/addons/webrtc_native/ (not checked in).
"""
import hashlib
from pathlib import Path
import shutil
import sys
import tempfile
import urllib.request
import zipfile

VERSION = '1.2.2-stable'
URL = f'https://github.com/godotengine/webrtc-native/releases/download/{VERSION}/godot-extension-webrtc_native.zip'
SHA256 = '98e9446921740d995bd9ca1be48798dc3c2ceed51e044a25ce18b3cff11f56e5'  # pragma: allowlist secret
ROOT = Path(__file__).resolve().parent.parent
TARGET = ROOT / 'native/addons/webrtc_native'
STAMP = TARGET / '.version'
LIBRARIES = {
    'linux.{0}.x86_64': 'libwebrtc_native.linux.template_{0}.x86_64.so',
    'macos.{0}': 'libwebrtc_native.macos.template_{0}.universal.framework',
    'windows.{0}.x86_64': 'libwebrtc_native.windows.template_{0}.x86_64.dll',
    'android.{0}.arm64': 'libwebrtc_native.android.template_{0}.arm64.so',
    'android.{0}.x86_64': 'libwebrtc_native.android.template_{0}.x86_64.so',
    'ios.{0}.arm64': 'libwebrtc_native.ios.template_{0}.arm64.dylib',
}


def main() -> None:
    if STAMP.is_file() and STAMP.read_text().strip() == SHA256:
        return
    with tempfile.TemporaryDirectory() as temp:
        archive = Path(temp) / 'webrtc.zip'
        print(f'Downloading webrtc-native {VERSION}…', file=sys.stderr)
        with urllib.request.urlopen(URL, timeout=120) as response, archive.open('wb') as out:
            shutil.copyfileobj(response, out)
        if hashlib.sha256(archive.read_bytes()).hexdigest() != SHA256:
            raise SystemExit('webrtc-native archive hash mismatch; refusing to install it')
        extracted = Path(temp) / 'x'
        with zipfile.ZipFile(archive) as bundle:
            bundle.extractall(extracted)
        source = extracted / 'addons/webrtc_native'
        shutil.rmtree(TARGET, ignore_errors=True)
        (TARGET / 'lib').mkdir(parents=True)
        for notice in source.glob('LICENSE.*'):
            shutil.copy2(notice, TARGET / notice.name)
        lines = ['[configuration]', '', 'entry_symbol = "webrtc_extension_init"', 'compatibility_minimum = 4.3', '', 'exclude_tags = ["web", "no-webrtc"]', '', '[libraries]', '']
        for build in ('debug', 'release'):
            for key, name in LIBRARIES.items():
                library = source / 'lib' / name.format(build)
                if library.is_dir():
                    shutil.copytree(library, TARGET / 'lib' / library.name, symlinks=True)
                else:
                    shutil.copy2(library, TARGET / 'lib' / library.name)
                lines.append(f'{key.format(build)} = "lib/{library.name}"')
            lines.append('')
        (TARGET / 'webrtc_native.gdextension').write_text('\n'.join(lines))
    STAMP.write_text(SHA256 + '\n')
    print(f'Installed webrtc-native {VERSION} in {TARGET.relative_to(ROOT)}', file=sys.stderr)


if __name__ == '__main__':
    main()
