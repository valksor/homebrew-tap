# valksor/tap

Homebrew tap for Valksor tools:

- [margrave](https://github.com/valksor/margrave): an on-demand skill router with one skill store, ranked search and load on demand.
- [Sleepky](https://github.com/valksor/sleepky): a menu bar switch that turns your Mac's keyboard off, so you can clean it without typing.

## Install

### margrave

```sh
brew install valksor/tap/margrave
```

Platforms: macOS arm64, Linux x64, Linux arm64.

Margrave ships as a self-contained binary. The Linux binaries require glibc.

### Sleepky

```sh
brew install --cask valksor/tap/sleepky
```

Platforms: macOS 15 or later, on Apple silicon and Intel.

The first time you switch the keyboard off, macOS asks you to give Sleepky a permission. The [Sleepky README](https://github.com/valksor/sleepky#permission) explains which one and why.

## How the tap stays current

Each tool has its own scheduled workflow that follows its releases.

### margrave

The "Update margrave formula" workflow is scheduled to run every 15 minutes. It reads the latest release of `valksor/margrave`, verifies each of the three release assets with `gh attestation verify`, and only then updates `Formula/margrave.rb` and pushes.

### Sleepky

The "Update sleepky cask" workflow is also scheduled to run every 15 minutes. It updates `Casks/sleepky.rb` only when the latest release of `valksor/sleepky` is newer than the cask. Before it pushes, it checks with `gh attestation verify` that the zip comes from Sleepky's release workflow, and that the app in the zip has the version of the release. If the latest release is older than the cask, the workflow fails and leaves the cask alone.

### Scheduled runs

GitHub can delay or skip scheduled runs.

GitHub disables scheduled workflows in a public repository after 60 days without repository activity. To re-enable the schedule, open Actions, select the workflow, and click "Enable workflow". Do this for each workflow.

## Render the margrave formula by hand

```sh
scripts/render-formula.sh VERSION SHA_MACOS_ARM64 SHA_LINUX_X64 SHA_LINUX_ARM64
```

`VERSION` is `MAJOR.MINOR.PATCH` without the `v`. Each SHA is the lowercase 64-character SHA-256 of the matching release asset. The script refuses any other input and writes `Formula/margrave.rb`.

## License

BSD 3-Clause. See `LICENSE`.
