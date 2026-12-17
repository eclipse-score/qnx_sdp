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

set -eu

if [ "$#" -ge 2 ] && [ "$1" = "--runfile" ]; then
    source_dir="${RUNFILES_DIR:-$0.runfiles}/$2"
    shift 2
    if [ -d "$source_dir" ]; then
        source_dir=$(realpath -e -- "$source_dir")
    fi
    cd -- "${BUILD_WORKING_DIRECTORY:-$PWD}"
else
    repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
    source_dir="$repo_root/bazel-bin/qnx_sdp_805"
fi

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "Usage: $0 DESTINATION" >&2
    exit 1
fi

destination=$1

if [ ! -d "$source_dir" ]; then
    echo "SDP output not found: $source_dir. Build //:qnx_sdp_805 first." >&2
    exit 1
fi

source_path=$(realpath -e -- "$source_dir")
destination_path=$(realpath -m -- "$destination")
case "$destination_path/" in
    "$source_path/"*)
        echo "Destination must not be inside the SDP output: $destination" >&2
        exit 1
        ;;
esac

if ! mkdir -- "$destination"; then
    echo "Could not create destination: $destination" >&2
    exit 1
fi

if ! cp -aL -- "$source_dir/." "$destination"; then
    echo "Copy failed; the destination may contain an incomplete copy: $destination" >&2
    exit 1
fi

if ! chmod -R u+w -- "$destination"; then
    echo "Failed to make the destination owner-writable: $destination" >&2
    exit 1
fi