#!/usr/bin/env bash
# Builds the .rpm for the Fedora release this runs on, into dist/.
#
#   ./packaging/build-rpm.sh
#
# The source archive is made from the tracked files with the same top folder GitHub
# gives its release archives, so packaging/immichksync.spec builds unchanged from
# either. Run as root, as the release workflow does, and the build dependencies are
# installed from the spec first.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SPEC="${ROOT}/packaging/immichksync.spec"
VERSION="$(awk '/^Version:/ { print $2 }' "${SPEC}")"
TOP="$(mktemp -d)"
trap 'rm -rf "${TOP}"' EXIT

mkdir -p "${TOP}/SOURCES" "${TOP}/stage/immich-ksync-${VERSION}"
if git -C "${ROOT}" rev-parse --git-dir >/dev/null 2>&1; then
    git -C "${ROOT}" ls-files -z \
        | (cd "${ROOT}" && xargs -0 cp --parents -t "${TOP}/stage/immich-ksync-${VERSION}")
else
    cp -a "${ROOT}/." "${TOP}/stage/immich-ksync-${VERSION}"
    rm -rf "${TOP}/stage/immich-ksync-${VERSION}/build" "${TOP}/stage/immich-ksync-${VERSION}/dist"
fi
tar -C "${TOP}/stage" -czf "${TOP}/SOURCES/immichksync-${VERSION}.tar.gz" "immich-ksync-${VERSION}"

if [[ "$(id -u)" == 0 ]]; then
    dnf builddep -y "${SPEC}"
fi
rpmbuild -bb --define "_topdir ${TOP}" "${SPEC}"

mkdir -p "${ROOT}/dist"
for rpm in "${TOP}"/RPMS/*/*.rpm; do
    # Debug information is not published.
    [[ "${rpm}" == *-debuginfo-* || "${rpm}" == *-debugsource-* ]] && continue
    cp "${rpm}" "${ROOT}/dist/"
    echo "Built dist/$(basename "${rpm}")"
done
