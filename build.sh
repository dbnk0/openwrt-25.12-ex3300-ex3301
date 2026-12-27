#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ./build.sh [prepare]
#
# Download OpenWrt to ./openwrt, apply the patches and build the images.
# With "prepare", stop before the build, for example to run "make menuconfig".
# An existing ./openwrt is built as it is. Delete it to start again.

set -eu
cd "$(dirname "$0")"

base=$(cat BASE)

if [ ! -e openwrt ]; then
	# The package versions depend on the history, so do not use --depth
	git clone --filter=blob:none --branch "$base" \
		https://github.com/openwrt/openwrt.git openwrt

	# Works without a Git identity. The fixed dates give everyone the same image timestamps
	GIT_COMMITTER_NAME=build GIT_COMMITTER_EMAIL=build@localhost \
		git -C openwrt -c commit.gpgSign=false am --committer-date-is-author-date \
		"$PWD"/patches/*.patch

	(
		cd openwrt
		./scripts/feeds update -a
		./scripts/feeds install -a
		cp ../config.seed .config
		make defconfig
	)
	touch openwrt/.prepared
elif [ ! -e openwrt/.prepared ]; then
	echo "./openwrt is incomplete. Delete it and try again." >&2
	exit 1
fi

[ "${1:-}" != prepare ] || exit 0

make -C openwrt download
make -C openwrt -j"$(nproc)"

echo "Images: $PWD/openwrt/bin/targets/econet/en751627"
