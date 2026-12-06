"""Exercise the rolling ZIP contract without creating multi-gigabyte files."""
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

HELPER = Path(__file__).with_name("pack-playable-zip.py")


class PlayableZip(unittest.TestCase):
    def test_single_split_and_oversized_entry(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            src = root / "jazz-playable.zip"
            originals = {f"jazz/sub/file {i}.dat": bytes([i]) * 450 for i in range(8)}
            with zipfile.ZipFile(src, "w", compression=zipfile.ZIP_STORED) as out:
                out.writestr("jazz/empty/", b"")
                for path, data in originals.items():
                    out.writestr(path, data)

            def pack(folder, cap, check=True):
                return subprocess.run(
                    [sys.executable, str(HELPER), str(src), str(root / folder), "--cap", str(cap)],
                    capture_output=True, text=True, check=check,
                )

            pack("single", 7000)
            self.assertEqual((root / "single" / src.name).read_bytes(), src.read_bytes())
            pack("parts", 1600)
            parts = sorted((root / "parts").glob("*.zip"))
            self.assertGreater(len(parts), 1)
            self.assertEqual(parts[0].name, "jazz-playable-part01.zip")
            seen = {}
            for part in parts:
                self.assertLess(part.stat().st_size, 1600)
                with zipfile.ZipFile(part) as z:
                    self.assertIsNone(z.testzip())
                    for name in z.namelist():
                        self.assertNotIn(name, seen)
                        seen[name] = z.read(name)
                    z.extractall(root / "Mods")
            self.assertEqual(seen, {"jazz/empty/": b"", **originals})
            for path, data in originals.items():
                self.assertEqual((root / "Mods" / path).read_bytes(), data)
            error = pack("too-small", 400, check=False)
            self.assertNotEqual(error.returncode, 0)
            self.assertIn("cannot fit into a single ZIP asset", error.stderr)
            self.assertEqual(list((root / "too-small").iterdir()), [])


if __name__ == "__main__":
    unittest.main()
