#!/usr/bin/env python3
"""Update the Beech cask from the latest authenticated stable release."""

import hashlib
import json
import re
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CASK = ROOT / "Casks/beech.rb"
REPO = "valksor/beech"
VERSION = re.compile(r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\Z")
SHA = re.compile(r"[0-9a-f]{40}\Z")


def gh(*args):
    return subprocess.run(["gh", *args], check=True, text=True, stdout=subprocess.PIPE).stdout


def version(text):
    if not isinstance(text, str) or not VERSION.fullmatch(text):
        raise ValueError("Expected a stable MAJOR.MINOR.PATCH version")
    return tuple(map(int, text.split(".")))


def current_version():
    if not CASK.exists():
        return None
    contents = CASK.read_text()
    versions = re.findall(r'^  version "([^"\n]*)"$', contents, re.MULTILINE)
    digests = re.findall(r'^  sha256 "([^"\n]*)"$', contents, re.MULTILINE)
    if len(versions) != 1 or len(digests) != 1 or not re.fullmatch(r"[0-9a-f]{64}", digests[0]):
        raise ValueError("Cask must have one version and one SHA-256")
    return version(versions[0]), digests[0]


def archive_version(archive, expected):
    with tarfile.open(archive, "r:gz") as tar:
        members = [member for member in tar.getmembers() if member.name == "VERSION"]
        if len(members) != 1 or not members[0].isfile() or members[0].size > 128:
            raise ValueError("Archive must contain one regular VERSION file")
        contents = tar.extractfile(members[0]).read()
        if contents != (expected + "\n").encode():
            raise ValueError("Archive VERSION does not match the release")


def render(release_version, digest):
    return f'''cask "beech" do
  version "{release_version}"
  sha256 "{digest}"

  url "https://github.com/valksor/beech/releases/download/v#{{version}}/beech-v#{{version}}-darwin-arm64.tar.gz"
  name "Beech"
  desc "Manage tools and context for coding agents"
  homepage "https://github.com/valksor/beech"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  binary "beech"
end
'''


def update():
    release = json.loads(gh("release", "view", "--repo", REPO, "--json", "tagName,isDraft,isPrerelease"))
    if not isinstance(release, dict):
        raise ValueError("Release response must be an object")
    if release.get("isDraft") is not False or release.get("isPrerelease") is not False:
        raise ValueError("Latest release must be published and stable")
    tag = release.get("tagName")
    if not isinstance(tag, str) or not tag.startswith("v"):
        raise ValueError("Latest release tag must start with v")
    release_version = tag[1:]
    target = version(release_version)
    current = current_version()
    if current is not None and target < current[0]:
        raise ValueError("Latest release is older than the cask")

    commit = json.loads(gh("api", f"repos/{REPO}/commits/{tag}"))
    if not isinstance(commit, dict):
        raise ValueError("Commit response must be an object")
    parents = commit.get("parents")
    if not isinstance(parents, list) or len(parents) != 1:
        raise ValueError("Release tag commit must have one parent")
    parent = parents[0].get("sha") if isinstance(parents[0], dict) else None
    if not isinstance(parent, str) or not SHA.fullmatch(parent):
        raise ValueError("Release tag parent must be a commit SHA")

    asset = f"beech-{tag}-darwin-arm64.tar.gz"
    with tempfile.TemporaryDirectory() as temp:
        gh("release", "download", tag, "--repo", REPO, "--dir", temp, "--pattern", asset)
        archive = Path(temp) / asset
        gh("attestation", "verify", str(archive), "--repo", REPO,
           "--signer-workflow", f"{REPO}/.github/workflows/release.yml",
           "--source-ref", "refs/heads/master", "--source-digest", parent,
           "--deny-self-hosted-runners")
        archive_version(archive, release_version)
        with archive.open("rb") as source:
            digest = hashlib.file_digest(source, "sha256").hexdigest()
    if current is not None and current[0] == target:
        if current[1] != digest:
            raise ValueError("Release archive digest differs from the cask")
        print(f"up to date: {release_version}")
        return False
    with tempfile.NamedTemporaryFile(mode="w", dir=CASK.parent, delete=False) as output:
        temporary = Path(output.name)
        try:
            output.write(render(release_version, digest))
            output.flush()
            temporary.chmod(0o644)
            temporary.replace(CASK)
        finally:
            temporary.unlink(missing_ok=True)
    print(f"updated Beech cask to {release_version}")
    return True


if __name__ == "__main__":
    try:
        changed = update()
        if len(sys.argv) > 1:
            Path(sys.argv[1]).write_text(f"changed={str(changed).lower()}\n")
    except (ValueError, OSError, subprocess.CalledProcessError, tarfile.TarError, json.JSONDecodeError) as error:
        print(f"Beech update failed: {error}", file=sys.stderr)
        sys.exit(1)
