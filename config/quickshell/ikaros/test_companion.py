import json
import os
import pathlib
import stat
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import backend


class NotesTests(unittest.TestCase):
    def test_roundtrip_private_and_failed_replace(self):
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory) / "notes" / "notes.txt"
            with patch.object(backend, "NOTES", path):
                self.assertEqual(backend.read_notes(), {"text": "", "version": "missing"})
                original = "Olá 世界 🌙\r\nSecond line\rLast\n"
                version = backend.write_notes(original, "missing")
                self.assertEqual(backend.read_notes(), {"text": original, "version": version})
                self.assertEqual(stat.S_IMODE(path.stat().st_mode), 0o600)
                with patch.object(backend.os, "replace", side_effect=OSError("failure")):
                    with self.assertRaises(OSError):
                        backend.write_notes("new content", version)
                self.assertEqual(backend.read_notes()["text"], original)
                self.assertEqual({p.name for p in path.parent.iterdir()}, {"notes.txt", ".notes.lock"})

    def test_read_error_is_not_empty_note(self):
        with patch.object(backend, "NOTES", pathlib.Path("/unimportant")), \
             patch.object(backend, "notes_lock") as lock, \
             patch.object(pathlib.Path, "read_bytes", side_effect=PermissionError):
            lock.return_value.__enter__.return_value = None
            with self.assertRaises(PermissionError):
                backend.read_notes()

    def test_concurrent_writers_and_stale_version(self):
        script = pathlib.Path(backend.__file__)
        with tempfile.TemporaryDirectory() as home:
            env = {**os.environ, "HOME": home}
            payloads = [json.dumps({"text": text, "version": "missing"}) + "\n" for text in ("first", "second")]
            processes = [subprocess.Popen(["python3", str(script), "notes-write"], stdin=subprocess.PIPE,
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=env) for _ in payloads]
            for process, payload in zip(processes, payloads):
                process.stdin.write(payload)
                process.stdin.close()
            for process in processes:
                process.wait(timeout=10)
                process.stdout.close()
                process.stderr.close()
            self.assertEqual(sorted(p.returncode for p in processes), [0, 3])
            path = pathlib.Path(home) / ".local/state/ikaros/notes.txt"
            self.assertIn(path.read_text(), ("first", "second"))
            before = path.read_bytes()
            stale = subprocess.run(["python3", str(script), "notes-write"], input=payloads[0], text=True,
                                   capture_output=True, env=env)
            self.assertEqual(stale.returncode, 3)
            self.assertEqual(path.read_bytes(), before)


class PhoneTests(unittest.TestCase):
    def test_phone_states(self):
        path = "/modules/kdeconnect/devices/phone"

        def check(values, expected):
            def command(args, **kwargs):
                if "tree" in args:
                    return path
                value = values.get(args[-1])
                if value is None:
                    raise subprocess.TimeoutExpired(args, kwargs["timeout"])
                return json.dumps({"data": value})
            with patch.object(backend.subprocess, "check_output", side_effect=command):
                self.assertEqual(backend.phone(), expected)

        base = {"type": "phone", "isPaired": True}
        check({**base, "isReachable": False}, "Phone disconnected")
        check(base, "Phone unavailable")
        check({**base, "isReachable": True, "charge": 75}, "Connected · Battery 75%")
        check({**base, "isReachable": True}, "Connected · Battery unavailable")

    def test_deadline_does_not_report_unqueried_devices_disconnected(self):
        paths = "\n".join("/modules/kdeconnect/devices/p" + str(i) for i in range(10))
        now = [0.0]
        calls = []

        def command(args, **kwargs):
            calls.append(kwargs["timeout"])
            now[0] += 1
            if "tree" in args:
                return paths
            return json.dumps({"data": {"type": "phone", "isPaired": True, "isReachable": False}[args[-1]]})

        with patch.object(backend.time, "monotonic", side_effect=lambda: now[0]), \
             patch.object(backend.subprocess, "check_output", side_effect=command):
            self.assertEqual(backend.phone(), "Phone unavailable")
        self.assertLessEqual(len(calls), 8)
        self.assertTrue(all(timeout <= 2 for timeout in calls))


class MediaTests(unittest.TestCase):
    def test_missing_metadata_and_untrusted_art(self):
        script = pathlib.Path(__file__).resolve().parents[2] / "waybar/media.sh"
        with tempfile.TemporaryDirectory() as directory:
            player = pathlib.Path(directory) / "playerctl"
            player.write_text("""#!/bin/sh
case "$*" in
  -l) echo spotify ;;
  *status) echo Playing ;;
  *'{{mpris:artUrl}}'*) echo file:///etc/passwd ;;
esac
""")
            player.chmod(0o755)
            env = {**os.environ, "PATH": directory + ":" + os.environ["PATH"]}
            result = subprocess.run(["sh", str(script), "--details"], env=env, text=True, capture_output=True, check=True)
            data = json.loads(result.stdout)
            self.assertEqual((data["title"], data["artist"], data["art"]), ("", "", ""))
            self.assertEqual((data["position"], data["duration"]), (0, 0))
            self.assertTrue(data["playing"])


if __name__ == "__main__":
    unittest.main()
