#!/usr/bin/env bash
# Builds the .deb for the distribution this runs on, into dist/.
#
#   ./packaging/build-deb.sh [version-suffix]
#
# The suffix tells builds for different releases apart, e.g. "~deb13" or
# "~ubuntu26.04". It sorts below the plain version, so a package from the
# distribution itself would win.
#
# Build dependencies come from packaging/debian/control:
#   sudo apt-get build-dep ./packaging    (run from a copy with debian/ in place)
# or let this script install them when run as root, as the release workflow does.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUFFIX="${1:-}"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

# Build from a clean copy of the tracked files, so a local build directory or
# dist/ never ends up inside the package.
mkdir -p "${WORK}/src"
if git -C "${ROOT}" rev-parse --git-dir >/dev/null 2>&1; then
    git -C "${ROOT}" ls-files -z | (cd "${ROOT}" && xargs -0 cp --parents -t "${WORK}/src")
else
    cp -a "${ROOT}/." "${WORK}/src"
    rm -rf "${WORK}/src/build" "${WORK}/src/dist"
fi
cp -r "${ROOT}/packaging/debian" "${WORK}/src/debian"

if [[ -n "${SUFFIX}" ]]; then
    sed -i "1s/(\([^)]*\))/(\1${SUFFIX})/" "${WORK}/src/debian/changelog"
fi

cd "${WORK}/src"
if [[ "$(id -u)" == 0 ]]; then
    apt-get build-dep -y ./
fi
dpkg-buildpackage -b -us -uc

mkdir -p "${ROOT}/dist"
for deb in "${WORK}"/*.deb; do
    # Debug symbols are not published.
    [[ "${deb}" == *-dbgsym_* ]] && continue
    cp "${deb}" "${ROOT}/dist/"
    echo "Built dist/$(basename "${deb}")"
done
