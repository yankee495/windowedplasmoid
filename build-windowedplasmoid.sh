#!/usr/bin/env bash
# ==============================================================================
# SELF-CONTAINED windowedplasmoid PATCHER & BUILDER FOR CACHYOS / ARCH
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$SCRIPT_DIR/windowedplasmoid-newest"
PATCH_NAME="windowedplasmoid.patch"
MASTER_PATCH="$SCRIPT_DIR/$PATCH_NAME"

if [[ ! -f "$MASTER_PATCH" ]]; then
    echo "❌ Error: Patch file not found at $MASTER_PATCH"
    exit 1
fi

echo "🧹 Cleaning and preparing target directory..."
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR/upstream" "$TARGET_DIR/pkg"
cd "$TARGET_DIR/upstream"

echo "📦 Cloning fresh plasma-workspace blueprints for matching upstream source..."
git clone --depth=1 https://gitlab.archlinux.org/archlinux/packaging/packages/plasma-workspace.git
cd "$TARGET_DIR/upstream/plasma-workspace"

# Read the exact matching Plasma version from the downloaded upstream PKGBUILD
PLASMA_VER=$(grep -E '^pkgver=' PKGBUILD | head -n 1 | cut -d'=' -f2)
PLASMA_VER="${PLASMA_VER:-1.0.0}"

# Download & extract matching upstream plasma-workspace tarball without building it
makepkg --nobuild --nodeps --skippgpcheck

STOCK_PW=$(find "$TARGET_DIR/upstream/plasma-workspace/src" -type d -name "plasma-windowed" | head -n 1)
if [[ -z "$STOCK_PW" ]]; then
    echo "❌ Error: Could not locate stock plasma-windowed directory."
    exit 1
fi

echo "🗂️ Staging standalone windowedplasmoid-${PLASMA_VER} source & applying patch..."
cp -r "$STOCK_PW" "$TARGET_DIR/pkg/windowedplasmoid-${PLASMA_VER}"
patch -d "$TARGET_DIR/pkg/windowedplasmoid-${PLASMA_VER}" -p1 -i "$MASTER_PATCH"

# Remove stock org.kde.plasmawindowed.desktop.cmake if replaced by org.kde.windowedplasmoid.desktop.cmake
rm -f "$TARGET_DIR/pkg/windowedplasmoid-${PLASMA_VER}/org.kde.plasmawindowed.desktop.cmake"

# Create the source tarball
tar -czf "$TARGET_DIR/pkg/windowedplasmoid-${PLASMA_VER}.tar.gz" -C "$TARGET_DIR/pkg" "windowedplasmoid-${PLASMA_VER}"
rm -rf "$TARGET_DIR/pkg/windowedplasmoid-${PLASMA_VER}"

echo "📝 Generating standalone PKGBUILD (version ${PLASMA_VER})..."
cat <<EOF > "$TARGET_DIR/pkg/PKGBUILD"
# Maintainer: John
pkgname=windowedplasmoid
pkgver=${PLASMA_VER}
pkgrel=1
pkgdesc="Run KDE Plasma 6 widgets (plasmoids) as standalone windows with custom color schemes, isolated profiles, and System Monitor presets"
arch=('x86_64' 'x86_64_v3' 'x86_64_v4')
url="https://github.com"
license=('GPL-2.0-or-later')
depends=(
    'qt6-base'
    'qt6-declarative'
    'kconfig'
    'kcolorscheme'
    'ki18n'
    'kiconthemes'
    'kxmlgui'
    'kdbusaddons'
    'knotifications'
    'kpackage'
    'kstatusnotifieritem'
    'libplasma'
)
makedepends=(
    'cmake'
    'extra-cmake-modules'
    'ninja'
)
source=("\${pkgname}-\${pkgver}.tar.gz")
sha256sums=('SKIP')

build() {
    cmake -B build -S "\${pkgname}-\${pkgver}" \\
        -G Ninja \\
        -DCMAKE_INSTALL_PREFIX=/usr \\
        -DCMAKE_BUILD_TYPE=Release
    cmake --build build
}

package() {
    DESTDIR="\${pkgdir}" cmake --install build
}
EOF

echo "🚀 Compiling with all CPU cores and installing windowedplasmoid..."
cd "$TARGET_DIR/pkg"
MAKEFLAGS="-j$(nproc)" makepkg --syncdeps --install --noconfirm

echo "✅ Success! windowedplasmoid (${PLASMA_VER}-1) has been cleanly compiled and installed."
echo "NOTICE: Run this script again if a future Plasma / Qt update requires a rebuild."
