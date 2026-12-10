#!/usr/bin/env bash
# Minimal Usage Display installer for macOS and Linux. Unofficial; not affiliated with T3 Tools, Inc.
#
#   curl -fsSL https://raw.githubusercontent.com/juliobsz/minimal-usage-display/main/install.sh | bash
#
# Builds T3 Code's web frontend from the official source at the exact version you have
# installed, adds the usage rings, and puts the result in a fixed folder you pick once in
# View > Use Custom Frontend. Run it again after T3 Code updates.
#
# Environment overrides:
#   T3_VERSION         version to build (default: the one T3 Code last started)
#   MINIMAL_USAGE_DISPLAY_HOME   where the source and frontend live (default: ~/.minimal-usage-display)
#   T3CODE_HOME        T3 Code's data folder (default: ~/.t3)

set -euo pipefail

REPO="juliobsz/minimal-usage-display"
UPSTREAM="https://github.com/pingdotgg/t3code.git"
PATCH_URL="https://raw.githubusercontent.com/$REPO/main/patches/minimal-usage-display.patch"

HOME_DIR="${MINIMAL_USAGE_DISPLAY_HOME:-$HOME/.minimal-usage-display}"
T3_HOME="${T3CODE_HOME:-$HOME/.t3}"
SRC="$HOME_DIR/src"
FRONTEND="$HOME_DIR/frontend"

if [ -t 1 ]; then C='\033[36m'; G='\033[32m'; R='\033[31m'; B='\033[1m'; N='\033[0m'; else C= G= R= B= N=; fi
step() { printf "\n${C}> %s${N}\n" "$1"; }
fail() { printf "\n${R}x %s${N}\n" "$1" >&2; exit 1; }

printf "${B}Minimal Usage Display for T3 Code (unofficial)${N}\n"

# 1. Which T3 Code version is installed?
step "Finding your T3 Code version"
VERSION="${T3_VERSION:-}"
if [ -z "$VERSION" ] && [ -f "$T3_HOME/userdata/desktop-last-started-version" ]; then
  VERSION="$(tr -d '[:space:]' < "$T3_HOME/userdata/desktop-last-started-version")"
fi
if [ -z "$VERSION" ] && command -v t3 >/dev/null 2>&1; then
  VERSION="$(t3 --version | sed -E 's/^t3[[:space:]]+v?//' | tr -d '[:space:]')"
fi
[ -n "$VERSION" ] || fail "Couldn't find T3 Code. Open the desktop app once, or set T3_VERSION (see About T3 Code)."
VERSION="${VERSION#v}"
TAG="v$VERSION"
echo "  T3 Code $VERSION"

# 2. Tools: git and Vite+ (vp), which T3 Code builds with.
step "Checking tools"
command -v git >/dev/null 2>&1 || fail "Git is required. Install it and run this again."
if ! command -v vp >/dev/null 2>&1; then
  echo "  Installing Vite+ (https://viteplus.dev)"
  curl -fsSL https://vite.plus | bash
  for dir in "${VP_HOME:-$HOME/.vite-plus}/bin" "$HOME/.local/bin" \
    "${XDG_DATA_HOME:-$HOME/.local/share}/vite-plus/bin" "$HOME/Library/Application Support/vite-plus/bin"; do
    [ -d "$dir" ] && PATH="$dir:$PATH"
  done
  export PATH
  command -v vp >/dev/null 2>&1 ||
    fail "Vite+ installed, but this shell can't see it yet. Open a new terminal and run the installer again."
fi
echo "  git and vp found"

# 3. Official source at that exact version.
step "Getting T3 Code $TAG from github.com/pingdotgg/t3code"
mkdir -p "$HOME_DIR"
no_tag="No release tag $TAG upstream. A local or preview build of T3 Code can't be matched."
if [ ! -d "$SRC/.git" ]; then
  git -c core.autocrlf=false clone --quiet --depth 1 --branch "$TAG" "$UPSTREAM" "$SRC" || fail "$no_tag"
else
  git -C "$SRC" -c core.autocrlf=false fetch --quiet --depth 1 origin "refs/tags/$TAG:refs/tags/$TAG" || fail "$no_tag"
  git -C "$SRC" -c core.autocrlf=false checkout --quiet --force "$TAG"
  # Keeps node_modules (ignored) so updates install faster.
  git -C "$SRC" clean --quiet -fd
fi
git -C "$SRC" config core.autocrlf false

# 4. The patch: from this checkout when run locally, else from GitHub.
step "Adding the usage rings"
PATCH="$HOME_DIR/minimal-usage-display.patch"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/patches/minimal-usage-display.patch" ]; then
  cp "$SCRIPT_DIR/patches/minimal-usage-display.patch" "$PATCH"
else
  curl -fsSL "$PATCH_URL" -o "$PATCH"
fi
git -C "$SRC" apply --whitespace=nowarn "$PATCH" ||
  fail "The patch doesn't fit T3 Code $VERSION yet. Check https://github.com/$REPO/issues, or open one with your version."

# 5. Build.
step "Installing dependencies (first run takes a few minutes)"
(cd "$SRC" && vp install)
step "Building the frontend"
(cd "$SRC/apps/web" && vp build)
[ -f "$SRC/apps/web/dist/index.html" ] || fail "The build finished without apps/web/dist/index.html."

# 6. Publish to the fixed folder T3 Code watches; it reloads when index.html lands.
step "Installing to $FRONTEND"
rm -rf "$FRONTEND"
mkdir -p "$FRONTEND"
cp -R "$SRC/apps/web/dist/." "$FRONTEND/"
printf "%s" "$VERSION" > "$HOME_DIR/version"

copied=""
if command -v pbcopy >/dev/null 2>&1; then printf "%s" "$FRONTEND" | pbcopy && copied=" (copied to your clipboard)"
elif command -v wl-copy >/dev/null 2>&1; then printf "%s" "$FRONTEND" | wl-copy && copied=" (copied to your clipboard)"
elif command -v xclip >/dev/null 2>&1; then printf "%s" "$FRONTEND" | xclip -selection clipboard && copied=" (copied to your clipboard)"
fi

printf "\n${G}Done. Built for T3 Code %s.${N}\n\n" "$VERSION"
echo "First time? In T3 Code open View > Use Custom Frontend..., paste this folder$copied"
echo "and choose Trust and Use:"
printf "\n  ${B}%s${N}\n\n" "$FRONTEND"
echo "Already using it? T3 Code reloads by itself."
echo "After T3 Code updates, run this command again."
