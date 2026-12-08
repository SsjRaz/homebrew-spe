# SPE for Homebrew

Install the Systems Performance Engine developer preview on Apple Silicon with macOS 15 or later, Homebrew and current Apple Command Line Tools.

```sh
brew install --build-from-source SsjRaz/spe/spe
spe --version
brew test SsjRaz/spe/spe
```

Homebrew verifies the source archive and compiles SPE against Apple’s SDK libcurl. It installs CMake and Python 3.13 as needed. The study driver uses its own Python environment with checksum-pinned PyYAML. Use trusted application revisions because SPE executes their configured build and start commands with your permissions. [First study, supported workflows and limitations](https://github.com/SsjRaz/systems-performance-engine/blob/f49cda0f75f326469a940d29dc647fcbfb8533d8/docs/DEVELOPER-PREVIEW.md)

## Try a recorded diagnosis

Reproduce the PostgreSQL example without starting Docker or a database.

```sh
evidence="$(brew --prefix spe)/share/spe/automated-diagnosis-linux.tar.gz"
cd "$(mktemp -d)"
tar -xzf "$evidence"
spe analyze automated-diagnosis/postgres/regression/manifest.json
```

## Upgrade or uninstall

```sh
brew update
brew upgrade --build-from-source SsjRaz/spe/spe
```

To remove all installed SPE versions, including older versions retained after an upgrade, run the following command. You can then run `brew untap SsjRaz/spe` to remove the tap. Your study output remains in the directory you selected.

```sh
brew uninstall --force SsjRaz/spe/spe
```

## Source identity

The formula for `v0.6.0-preview.1` records the upstream commit and tree in `$(brew --prefix spe)/share/spe/BUILD-INFO`. The CLI reports the engine version `0.6.0`. [SPE source release](https://github.com/SsjRaz/systems-performance-engine/releases/tag/v0.6.0-preview.1)

| Input | Identity |
| --- | --- |
| SPE commit | `f49cda0f75f326469a940d29dc647fcbfb8533d8` |
| SPE tree | `7d6caece6d4d0f6bf182b99f225c725f13ea8b93` |
| SPE source archive SHA-256 | `d495c61e40c1318e1f8c7206a0070807771106a9a36ba3061c41e55e6e047abd` |
| PyYAML 6.0.3 source SHA-256 | `d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f` |
| Vendored nlohmann/json 3.12.0 header SHA-256 | `aaf127c04cb31c406e5b04a63f1ae89369fccde6d8fa7cdda1ed4f32dfc5de63` |

## Git and CMake fallback

With Apple Command Line Tools installed, build the same commit in a fresh checkout.

```sh
brew install cmake python@3.13
git clone https://github.com/SsjRaz/systems-performance-engine.git
cd systems-performance-engine
git checkout --detach f49cda0f75f326469a940d29dc647fcbfb8533d8
test "$(git rev-parse 'HEAD^{tree}')" = 7d6caece6d4d0f6bf182b99f225c725f13ea8b93 || exit 1
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF
cmake --build build --target spe --parallel
./build/spe --version
```

For YAML project discovery in this fallback build, activate a Python 3.13 environment. The hash below selects the CPython 3.13 Apple Silicon wheel for PyYAML 6.0.3.

```sh
"$(brew --prefix python@3.13)/bin/python3.13" -m venv build/venv
source build/venv/bin/activate
echo 'PyYAML==6.0.3 --hash=sha256:2283a07e2c21a2aa78d9c4442724ec1eb15f5e42a723b99cb3d822d48f5f7ad1' | python -m pip install --no-deps --require-hashes --only-binary=:all: -r /dev/stdin
```

## Installation tests

The Apple Silicon workflow verifies a clean start, source provenance, SDK linkage, isolated Python, CLI studies and replay of the diagnostic report. It upgrades the formula, retains two SPE versions, uninstalls both and checks Homebrew’s Cellar and links. Manually dispatched runs in the public tap install through the fully qualified Homebrew name and verify the public Git origin. [Installation runs](https://github.com/SsjRaz/homebrew-spe/actions/workflows/source-install.yml)
