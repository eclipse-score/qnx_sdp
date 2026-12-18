#!/usr/bin/env bash

# *******************************************************************************
# Copyright (c) 2026 Contributors to the Eclipse Foundation
#
# See the NOTICE file(s) distributed with this work for additional
# information regarding copyright ownership.
#
# This program and the accompanying materials are made available under the
# terms of the Apache License Version 2.0 which is available at
# https://www.apache.org/licenses/LICENSE-2.0
#
# SPDX-License-Identifier: Apache-2.0
# *******************************************************************************

set -euo pipefail

script="${RUNFILES_DIR:-$0.runfiles}/$1"
tmp_root=$(mktemp -d "${TEST_TMPDIR:-/tmp}/sdp_copy_test.XXXXXX")
cleanup() {
    find "$tmp_root" -type d -exec chmod u+rwx -- {} \; 2>/dev/null || true
    rm -rf -- "$tmp_root"
}
trap cleanup EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

# Set up fake read-only SDP source tree inside a mock runfiles dir
fake_runfiles="$tmp_root/runfiles"
src="$fake_runfiles/_main/qnx_sdp_805"
mkdir -p \
    "$src/host/linux/x86_64/usr/bin" \
    "$src/target/qnx/aarch64le/lib"
printf '# BUILD\n' > "$src/BUILD.bazel"
: > "$src/REPO.bazel"
printf '#!/bin/sh\necho qcc\n' > "$src/host/linux/x86_64/usr/bin/qcc"
chmod 0555 "$src/host/linux/x86_64/usr/bin/qcc"
ln -s qcc "$src/host/linux/x86_64/usr/bin/q++"
ln -s host "$src/host_link"
ln -s nonexistent.so.1 "$src/target/qnx/aarch64le/lib/libbroken.so"
chmod 0444 "$src/BUILD.bazel" "$src/REPO.bazel"
find "$src" -depth -type d -exec chmod 0555 -- {} +

run_copy() {
    RUNFILES_DIR="$fake_runfiles" "$script" --runfile _main/qnx_sdp_805 "$@"
}

# 1. Copy read-only tree: preserve symlinks (incl. dangling) and exec bits, add u+w, no nesting
dest="$tmp_root/out/sdp"
run_copy "$dest"

[ -f "$dest/BUILD.bazel" ] || fail "BUILD.bazel missing at destination root"
[ -f "$dest/REPO.bazel" ] || fail "REPO.bazel missing at destination root"
[ ! -e "$dest/qnx_sdp_805" ] || fail "Unexpected nested qnx_sdp_805 directory"
[ -w "$dest/BUILD.bazel" ] || fail "BUILD.bazel is not writable"
[ ! -x "$dest/BUILD.bazel" ] || fail "BUILD.bazel should not be executable"
[ -w "$dest/host/linux/x86_64/usr/bin/qcc" ] || fail "qcc is not writable"
[ -x "$dest/host/linux/x86_64/usr/bin/qcc" ] || fail "qcc lost executable bit"
[ -L "$dest/host/linux/x86_64/usr/bin/q++" ] || fail "q++ symlink was not preserved"
[ "$(readlink "$dest/host/linux/x86_64/usr/bin/q++")" = "qcc" ] || fail "q++ symlink target changed"
[ -L "$dest/host_link" ] || fail "host_link directory symlink was not preserved"
[ -L "$dest/target/qnx/aarch64le/lib/libbroken.so" ] || fail "dangling symlink was not preserved"
[ "$(readlink "$dest/target/qnx/aarch64le/lib/libbroken.so")" = "nonexistent.so.1" ] || fail "dangling symlink target changed"

# 2. Relative destination resolves against BUILD_WORKING_DIRECTORY
work_dir="$tmp_root/caller_cwd"
mkdir -p "$work_dir"
BUILD_WORKING_DIRECTORY="$work_dir" run_copy rel/my_sdp
[ -f "$work_dir/rel/my_sdp/BUILD.bazel" ] || fail "Relative path did not resolve against BUILD_WORKING_DIRECTORY"

# 3. Existing empty directory succeeds without nesting
empty_dest="$tmp_root/empty_dir"
mkdir -p "$empty_dest"
run_copy "$empty_dest"
[ -f "$empty_dest/BUILD.bazel" ] || fail "Copy into empty dir failed"
[ ! -e "$empty_dest/qnx_sdp_805" ] || fail "Copy into empty dir nested target directory"

# 4. Existing non-empty directory fails without --force and succeeds with --force (even read-only)
existing="$tmp_root/existing"
mkdir -p "$existing/ro_sub"
printf 'old\n' > "$existing/ro_sub/stale.txt"
chmod 0444 "$existing/ro_sub/stale.txt"
chmod 0555 "$existing/ro_sub" "$existing"

if run_copy "$existing" 2>/dev/null; then
    fail "Expected overwrite without --force to fail"
fi
[ -f "$existing/ro_sub/stale.txt" ] || fail "Existing destination was modified on failure"

run_copy --force "$existing"
[ ! -e "$existing/ro_sub/stale.txt" ] || fail "Stale file remained after --force"
[ -f "$existing/BUILD.bazel" ] || fail "BUILD.bazel missing after --force"
[ ! -e "$existing/qnx_sdp_805" ] || fail "Unexpected nested dir after --force"

# 5. Unreadable non-empty directory must NOT be overwritten without --force, but succeeds with --force
unreadable="$tmp_root/unreadable"
mkdir -p "$unreadable/sub"
printf 'secret\n' > "$unreadable/sub/keep.txt"
chmod 0000 "$unreadable/sub" "$unreadable"

if run_copy "$unreadable" 2>/dev/null; then
    fail "Expected unreadable non-empty directory without --force to fail"
fi
chmod 0700 "$unreadable" "$unreadable/sub"
[ -f "$unreadable/sub/keep.txt" ] || fail "Unreadable directory contents were lost on failure"
chmod 0000 "$unreadable/sub" "$unreadable"

run_copy --force "$unreadable"
[ ! -e "$unreadable/sub/keep.txt" ] || fail "Stale unreadable file remained after --force"
[ -f "$unreadable/BUILD.bazel" ] || fail "BUILD.bazel missing after --force on unreadable dir"

# 6. Reject extra positional argument after --
if run_copy --force "$tmp_root/first" -- "$tmp_root/second" 2>/dev/null; then
    fail "Expected extra positional destination after -- to be rejected"
fi
[ ! -e "$tmp_root/second" ] || fail "Second destination should not have been created"

# 7. Unsafe destination (/) is rejected even with --force
if run_copy --force / 2>/dev/null; then
    fail "Expected filesystem root destination to be rejected"
fi

echo "All sdp_copy tests passed!"
