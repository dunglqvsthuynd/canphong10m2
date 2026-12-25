"""Fetch just the Windows templates from the official Godot 4.8 archive.

HTTP range reads avoid downloading templates for every other platform.
ZipFile verifies the extracted entries' CRC before they are installed.
"""
import io
import os
from pathlib import Path
from urllib.request import Request, urlopen
import zipfile

URL = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz"

class RemoteZip(io.RawIOBase):
    def __init__(self):
        with urlopen(Request(URL, method="HEAD"), timeout=45) as response:
            self.url = response.url
            self.length = int(response.headers["Content-Length"])
        self.position = 0
        self.cache = []

    def seekable(self): return True
    def readable(self): return True
    def tell(self): return self.position

    def seek(self, offset, whence=0):
        self.position = offset if whence == 0 else self.position + offset if whence == 1 else self.length + offset
        return self.position

    def read(self, size=-1):
        if size < 0: size = self.length - self.position
        if not size: return b""
        start = self.position
        end = min(self.length, start + size)
        for cached_start, data in self.cache:
            if cached_start <= start and end <= cached_start + len(data):
                self.position = end
                return data[start - cached_start:end - cached_start]
        request_end = min(self.length, max(end, start + 131072))
        request = Request(self.url, headers={"Range": f"bytes={start}-{request_end-1}"})
        with urlopen(request, timeout=90) as response:
            if response.status != 206: raise RuntimeError("Server does not support partial downloads")
            data = response.read()
        self.cache.append((start, data))
        self.position = end
        return data[:end-start]

def main():
    target = Path(os.environ["APPDATA"]) / "Godot/export_templates/4.8.stable"
    with zipfile.ZipFile(RemoteZip()) as archive:
        for name in ["windows_release_x86_64.exe", "windows_debug_x86_64.exe"]:
            path = target / name
            if path.exists():
                print(name + " already installed", flush=True)
                continue
            entry = "templates/" + name
            payload = archive.read(entry)
            path.write_bytes(payload)
            print(f"Installed {name}: {len(payload)} bytes", flush=True)

if __name__ == "__main__":
    main()
