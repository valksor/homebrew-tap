import importlib.util
import io
import json
import shutil
import subprocess
import tarfile
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("updater", Path(__file__).resolve().parents[1] / "scripts/update-beech.py")
updater = importlib.util.module_from_spec(spec)
spec.loader.exec_module(updater)


class UpdaterTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.cask = self.root / "beech.rb"
        self.archive = self.root / "fixture.tar.gz"
        self.tag = "v1.2.3"
        self.parent = "a" * 40
        self.release = {"tagName": self.tag, "isDraft": False, "isPrerelease": False}
        self.commit = {"parents": [{"sha": self.parent}]}
        self.calls = []
        self.rejected = False
        self.make_archive(b"1.2.3\n")
        patcher = patch.object(updater, "CASK", self.cask)
        patcher.start()
        self.addCleanup(patcher.stop)
        patcher = patch.object(updater, "gh", side_effect=self.gh)
        patcher.start()
        self.addCleanup(patcher.stop)

    def make_archive(self, contents, duplicates=False):
        with tarfile.open(self.archive, "w:gz") as tar:
            for name, data in [("beech", b"not executable"), ("VERSION", contents),
                               ("LICENSE", b"license"), ("THIRD_PARTY_NOTICES.md", b"notice"),
                               ("libexec/ripwire/ripwire", b"not executable")]:
                info = tarfile.TarInfo(name)
                info.size = len(data)
                tar.addfile(info, io.BytesIO(data))
            if duplicates:
                info = tarfile.TarInfo("VERSION")
                info.size = len(contents)
                tar.addfile(info, io.BytesIO(contents))

    def gh(self, *args):
        self.calls.append(args)
        if args[:2] == ("release", "view"):
            return json.dumps(self.release)
        if args[0] == "api":
            return json.dumps(self.commit)
        if args[:2] == ("release", "download"):
            shutil.copyfile(self.archive, Path(args[args.index("--dir") + 1]) / f"beech-{self.tag}-darwin-arm64.tar.gz")
            return ""
        if args[:2] == ("attestation", "verify"):
            if self.rejected:
                raise subprocess.CalledProcessError(1, args)
            return ""
        raise AssertionError(args)

    def test_bootstrap_pins_digest_and_expected_provenance(self):
        self.assertTrue(updater.update())
        cask = self.cask.read_text()
        self.assertIn('version "1.2.3"', cask)
        self.assertIn(updater.hashlib.sha256(self.archive.read_bytes()).hexdigest(), cask)
        self.assertIn('binary "beech"', cask)
        args = self.calls[-1]
        for flag, value in [("--repo", "valksor/beech"),
                            ("--signer-workflow", "valksor/beech/.github/workflows/release.yml"),
                            ("--source-ref", "refs/heads/master"), ("--source-digest", self.parent)]:
            self.assertEqual(args[args.index(flag) + 1], value)
        self.assertIn("--deny-self-hosted-runners", args)

    def test_unchanged_verifies_without_writing(self):
        digest = updater.hashlib.sha256(self.archive.read_bytes()).hexdigest()
        self.cask.write_text(updater.render("1.2.3", digest))
        before = self.cask.read_bytes()
        self.assertFalse(updater.update())
        self.assertEqual(before, self.cask.read_bytes())
        self.assertEqual(self.calls[-1][:2], ("attestation", "verify"))

    def test_unchanged_rejects_bad_attestation(self):
        self.cask.write_text(updater.render("1.2.3", "b" * 64))
        before = self.cask.read_bytes()
        self.rejected = True
        with self.assertRaises(subprocess.CalledProcessError):
            updater.update()
        self.assertEqual(before, self.cask.read_bytes())

    def test_unchanged_rejects_changed_archive(self):
        self.cask.write_text(updater.render("1.2.3", "b" * 64))
        before = self.cask.read_bytes()
        with self.assertRaises(ValueError):
            updater.update()
        self.assertEqual(before, self.cask.read_bytes())

    def test_downgrade_rejected(self):
        self.cask.write_text(updater.render("1.2.4", "b" * 64))
        before = self.cask.read_bytes()
        with self.assertRaises(ValueError):
            updater.update()
        self.assertEqual(before, self.cask.read_bytes())

    def test_bad_release_shapes_rejected(self):
        for key, value in [("isDraft", True), ("isPrerelease", True), ("tagName", "v1.02.3"), ("isDraft", None)]:
            with self.subTest(key=key, value=value):
                original = self.release[key]
                self.release[key] = value
                with self.assertRaises(ValueError):
                    updater.update()
                self.release[key] = original
                self.assertFalse(self.cask.exists())

    def test_parent_shape_rejected(self):
        for parents in [[], [{"sha": self.parent}, {"sha": self.parent}], [{"sha": "wrong"}]]:
            with self.subTest(parents=parents):
                self.commit["parents"] = parents
                with self.assertRaises(ValueError):
                    updater.update()
                self.assertFalse(self.cask.exists())

    def test_provenance_rejection_preserves_cask(self):
        self.cask.write_text(updater.render("1.0.0", "b" * 64))
        before = self.cask.read_bytes()
        self.rejected = True
        with self.assertRaises(subprocess.CalledProcessError):
            updater.update()
        self.assertEqual(before, self.cask.read_bytes())

    def test_wrong_and_duplicate_version_rejected(self):
        for contents, duplicates in [(b"1.2.2\n", False), (b"1.2.3", False), (b"1.2.3\n", True)]:
            with self.subTest(contents=contents, duplicates=duplicates):
                self.make_archive(contents, duplicates)
                with self.assertRaises(ValueError):
                    updater.update()
                self.assertFalse(self.cask.exists())

    def test_cask_is_valid_ruby(self):
        result = subprocess.run(["ruby", "-c"], input=updater.render("1.2.3", "b" * 64), text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_cask_renders_expected_artifact_and_link(self):
        ruby = '''
def cask(name, &block)
  raise unless name == "beech"
  instance_eval(&block)
end
def version(value = nil); @version = value if value; @version; end
def sha256(value); raise unless value == "b" * 64; end
def url(value); raise unless value.end_with?("/v1.2.3/beech-v1.2.3-darwin-arm64.tar.gz"); end
def name(value); end
def desc(value); end
def homepage(value); end
def depends_on(value); (@dependencies ||= []) << value; end
def binary(value); raise unless value == "beech"; end
''' + updater.render("1.2.3", "b" * 64) + '''
raise unless @dependencies == [{arch: :arm64}, {macos: :sonoma}]
'''
        result = subprocess.run(["ruby"], input=ruby, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_invalid_existing_cask_is_not_rewritten(self):
        self.cask.write_text('cask "beech" do\n  version "bad"\nend\n')
        before = self.cask.read_bytes()
        with self.assertRaises(ValueError):
            updater.update()
        self.assertEqual(before, self.cask.read_bytes())


if __name__ == "__main__":
    unittest.main()
