#!/bin/bash
# Project-local toolchains for macOS on Apple Silicon. No shell profile changes.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)-$(uname -m)" != Darwin-arm64 ]]; then
  echo 'This installer requires Apple Silicon macOS. With the pinned SDKs installed, run make test-start.' >&2
  exit 1
fi

tools="$PWD/.toolchains"
export CARGO_HOME="$tools/cargo" RUSTUP_HOME="$tools/rustup"
export PATH="$CARGO_HOME/bin:$tools/flutter/bin:$PATH"
mkdir -p "$tools/home" "$tools/pub-cache"
# Native hooks and the isolated server runner keep HOME and PATH but strip
# SDK environment variables. Reuse the same caches in the local test home.
for component in cargo rustup pub-cache; do
  link="$tools/home/.$component"
  if [[ ! -e "$link" && ! -L "$link" ]]; then
    ln -s "../$component" "$link"
  fi
done
scratch="$(mktemp -d "$tools/install.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
rust_version="$(awk -F '"' '/^channel = / {print $2; exit}' engine/rust-toolchain.toml)"
flutter_version="$(python3 -c 'import json; print(json.load(open(".fvmrc"))["flutter"])')"
fetch() {
  curl --fail --location --show-error --proto '=https' --proto-redir '=https' \
    --connect-timeout 15 --retry 2 -o "$2" "$1"
}

if [[ ! -x "$CARGO_HOME/bin/rustup" ]]; then
  echo "Installing rustup for Rust $rust_version"
  dist=https://static.rust-lang.org/rustup/dist/aarch64-apple-darwin/rustup-init
  fetch "$dist.sha256" "$scratch/rustup-init.sha256"
  fetch "$dist" "$scratch/rustup-init"
  (cd "$scratch" && awk 'NR == 1 {print $1 "  rustup-init"}' rustup-init.sha256 | shasum -a 256 -c -)
  chmod +x "$scratch/rustup-init"
  "$scratch/rustup-init" -y --no-modify-path --default-toolchain none
fi
rustup toolchain install "$rust_version" --profile minimal --component clippy,rustfmt,llvm-tools-preview
rustup default "$rust_version"

if [[ ! -x "$tools/flutter/bin/flutter" && ! -x .fvm/flutter_sdk/bin/flutter ]]; then
  echo "Installing Flutter $flutter_version with its bundled Dart SDK"
  base=https://storage.googleapis.com/flutter_infra_release/releases
  fetch "$base/releases_macos.json" "$scratch/releases.json"
  python3 - "$scratch" "$flutter_version" <<'PY'
import json
from pathlib import Path
import re
import sys
folder, version = Path(sys.argv[1]), sys.argv[2]
archive = f"stable/macos/flutter_macos_arm64_{version}-stable.zip"
release = next((r for r in json.loads((folder / "releases.json").read_bytes())["releases"]
                if r["archive"] == archive and r["version"] == version), None)
if not release or not re.fullmatch(r"[a-fA-F0-9]{64}", release["sha256"]):
    sys.exit(f"Missing official Flutter release or digest for {archive}")
(folder / "flutter.sha256").write_text(release["sha256"] + "  flutter.zip\n")
PY
  fetch "$base/stable/macos/flutter_macos_arm64_${flutter_version}-stable.zip" "$scratch/flutter.zip"
  (cd "$scratch" && shasum -a 256 -c flutter.sha256 && unzip -q flutter.zip)
  if [[ -e "$tools/flutter" ]]; then
    echo "Incomplete SDK already exists at $tools/flutter. Move it aside before retrying." >&2
    exit 1
  fi
  mv "$scratch/flutter" "$tools/flutter"
fi
