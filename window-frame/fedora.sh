#!/usr/bin/bash
# Builds Avola's window frame on Fedora, for the image build: Breeze's source comes from Fedora's own signed source package,
# in exactly the version of the binary package in the repos (nothing to pin, no other source).
#   window-frame/fedora.sh <out folder>   → <out>/usr/…/org.kde.kdecoration3/org.avola.breeze.so + <out>/version (Plasma's)
# Needs: cmake gcc-c++ patch cpio extra-cmake-modules qt6-qtbase-devel kdecoration-devel and kf6-{kcoreaddons,kconfig,
#        kguiaddons,ki18n,kiconthemes,kcolorscheme}-devel
set -euxo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); OUT=${1:?usage: fedora.sh <out folder>}
mkdir -p "${OUT}"
work=$(mktemp -d); cd "${work}"
dnf5 -y download --source plasma-breeze
rpm=$(ls plasma-breeze-*.src.rpm)
rpmkeys --checksig "${rpm}" | tee sig.txt
grep -q 'signatures OK' sig.txt
rpm2cpio "${rpm}" | cpio -idm --quiet
ver=$(rpm -qp --qf '%{VERSION}' "${rpm}")
mkdir src; tar -xf breeze-"${ver}".tar.* -C src --strip-components=1
bash "${HERE}/build.sh" "${work}/src" "${OUT}"
so=$(find "${OUT}" -name org.avola.breeze.so)
test -s "${so}"
if ldd "${so}" | grep 'not found'; then exit 1; fi
echo "${ver}" > "${OUT}/version"
