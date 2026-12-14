"""Verify the signed release AAB using official bundletool and the JDK."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BUNDLE = ROOT / 'build/app/outputs/bundle/release/app-release.aab'
TOOL = Path(os.environ.get('BUNDLETOOL_JAR', str(
    ROOT.parent / 'outputs/tools/bundletool-all-1.18.3.jar')))
ANDROID = '{http://schemas.android.com/apk/res/android}'
UPLOAD_SHA256 = '2B:28:75:5A:A7:69:13:91:7D:CE:CC:01:4D:65:45:97:9E:69:E5:46:3B:98:EF:3A:93:FB:7E:C1:A3:73:E0:64'


def jdk_tool(name):
    home = os.environ.get('JAVA_HOME')
    if home:
        return str(Path(home) / 'bin' / (name + '.exe' if os.name == 'nt' else name))
    return shutil.which(name) or str(Path(
        'C:/Program Files/Android/Android Studio/jbr/bin') / (name + '.exe'))


def command(*args):
    result = subprocess.run(args, cwd=ROOT, text=True, capture_output=True,
                            encoding='utf-8', errors='replace')
    assert result.returncode == 0, result.stderr[-3000:] or result.stdout[-3000:]
    return result.stdout


def main():
    pubspec = ROOT / 'pubspec.yaml'
    version, code = re.search(r'^version:\s*([^+\s]+)\+(\d+)\s*$',
                              pubspec.read_text(encoding='utf-8'), re.M).groups()
    assert f"'v{version}'" in (ROOT / 'lib/widgets/credits_dialog.dart').read_text(encoding='utf-8'), 'Update the credits version to match pubspec.yaml'
    assert BUNDLE.is_file() and BUNDLE.stat().st_size > 0, 'Build the release AAB first.'
    assert BUNDLE.stat().st_mtime >= pubspec.stat().st_mtime, 'Bundle predates pubspec.yaml; rebuild.'
    assert TOOL.is_file(), 'Provide official bundletool through BUNDLETOOL_JAR.'
    java = jdk_tool('java')
    command(java, '-jar', str(TOOL), 'validate', f'--bundle={BUNDLE}')
    manifest = ET.fromstring(command(java, '-jar', str(TOOL), 'dump', 'manifest',
                                    f'--bundle={BUNDLE}', '--module=base'))
    assert manifest.attrib['package'] == 'com.quivro.app'
    assert manifest.attrib[ANDROID + 'versionName'] == version
    assert manifest.attrib[ANDROID + 'versionCode'] == code
    assert manifest.find('application').attrib.get(ANDROID + 'debuggable', 'false') == 'false'
    config = json.loads(command(java, '-jar', str(TOOL), 'dump', 'config', f'--bundle={BUNDLE}'))
    assert config['optimizations']['uncompressNativeLibraries']['alignment'] == 'PAGE_ALIGNMENT_16K'
    libraries = []
    with zipfile.ZipFile(BUNDLE) as bundle:
        for name in bundle.namelist():
            if not name.endswith('.so') or not any(f'/{abi}/' in name for abi in ('arm64-v8a', 'x86_64')):
                continue
            data = bundle.read(name)
            assert data[:6] == b'\x7fELF\x02\x01', f'{name}: expected ELF64 little-endian'
            offset = struct.unpack_from('<Q', data, 32)[0]
            entry_size, count = struct.unpack_from('<HH', data, 54)
            for index in range(count):
                header = offset + index * entry_size
                if struct.unpack_from('<I', data, header)[0] == 1:
                    assert struct.unpack_from('<Q', data, header + 48)[0] >= 16384, f'{name}: ELF alignment'
            libraries.append(name)
    assert libraries, 'No 64-bit native libraries checked'
    signature = command(jdk_tool('jarsigner'), '-verify', str(BUNDLE))
    assert 'jar verified.' in signature and 'contains unsigned entries' not in signature
    certificate = command(jdk_tool('keytool'), '-printcert', '-jarfile', str(BUNDLE))
    assert 'SHA256: ' + UPLOAD_SHA256 in certificate, 'Release upload certificate changed'
    assert 'CN=Android Debug' not in certificate
    print(json.dumps({'package': manifest.attrib['package'], 'versionName': version,
                      'versionCode': int(code), 'bytes': BUNDLE.stat().st_size,
                      'sha256': hashlib.sha256(BUNDLE.read_bytes()).hexdigest(),
                      '64bitLibrariesChecked': len(libraries)}, indent=2))
    print('Bundle structure, version, upload signature and 16 KB alignment passed.')


if __name__ == '__main__':
    main()
