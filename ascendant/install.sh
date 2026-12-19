#!/usr/bin/env bash
# Opt-in tools for Apple Silicon. Does not link Homebrew packages or start services.
set -euo pipefail
[[ "$(uname -sm)" == "Darwin arm64" ]] || { echo "Requires Apple Silicon macOS." >&2; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
bin="$HOME/.local/bin"
go_dir="$HOME/.local/share/go1.27.5"
pg="$HOME/.local/share/ascendant/pgsql-18.7"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$bin"
export PATH="$go_dir/bin:/opt/homebrew/opt/node@24/bin:$bin:$PATH"
export GOTOOLCHAIN=local GOWORK=off GOENV=off GOBIN="$bin"

download() {
    curl -fsSL --retry 2 "$1" -o "$work/$2"
    echo "$3  $work/$2" | shasum -a 256 -c -
}

link_tool() {
    local target="$bin/${1##*/}"
    [[ "$1" -ef "$target" ]] && return 0
    ln -s "$1" "$target"
}

if [[ ! -x /opt/homebrew/opt/node@24/bin/node ]]; then
    brew install node@24
fi
if [[ ! -x "$go_dir/bin/go" ]]; then
    download https://go.dev/dl/go1.27.5.darwin-arm64.tar.gz go.tar.gz \
        fc3e42ad253316ca380b8c79650e5949a2070035240bcba14020400eef19d2b0
    mkdir -p "$go_dir"
    tar -xzf "$work/go.tar.gz" -C "$go_dir" --strip-components=1
fi
link_tool "$go_dir/bin/go"
link_tool "$go_dir/bin/gofmt"
[[ -x "$bin/gopls" ]] || go install golang.org/x/tools/gopls@v0.25.0
[[ -x "$bin/goimports" ]] || go install golang.org/x/tools/cmd/goimports@v0.54.0

# Private, relocatable tools for short-lived Unix-socket clusters only.
if [[ ! -x "$pg/bin/postgres" ]]; then
    download https://ftp.postgresql.org/pub/source/v18.7/postgresql-18.7.tar.bz2 pg.tar.bz2 \
        441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd
    tar -xjf "$work/pg.tar.bz2" -C "$work"
    (
        cd "$work/postgresql-18.7"
        ./configure --prefix="$pg" --without-icu --without-readline --without-zlib
        make -s -j6
        make -s install
    )
fi
link_tool "$here/ascendant-dev"
go version
gopls version
node --version
"$pg/bin/postgres" --version
echo 'Put ~/.local/bin on PATH, then run ascendant-dev setup in the Ascendant checkout.'
