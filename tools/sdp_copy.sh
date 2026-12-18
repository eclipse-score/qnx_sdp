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

usage() {
    echo "Usage: $0 [--force|-f] DESTINATION" >&2
}

source_dir=""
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

force=0
destination=""
while [ "$#" -gt 0 ]; do
    case "$1" in
        -f|--force)
            force=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage
            exit 1
            ;;
        *)
            if [ -n "$destination" ]; then
                usage
                exit 1
            fi
            destination=$1
            shift
            ;;
    esac
done

while [ "$#" -gt 0 ]; do
    if [ -n "$destination" ]; then
        usage
        exit 1
    fi
    destination=$1
    shift
done

if [ -z "$destination" ]; then
    usage
    exit 1
fi

if [ -z "$source_dir" ] || [ ! -d "$source_dir" ]; then
    echo "SDP output not found: ${source_dir:-<unresolved runfile>}. Build the QNX SDP target first." >&2
    exit 1
fi

source_path=$(realpath -e -- "$source_dir")
destination_path=$(realpath -m -- "$destination")
home_path=$(realpath -m -- "${HOME:-/nonexistent}")

if [ "$destination_path" = "/" ]; then
    echo "Refusing to copy to filesystem root: $destination" >&2
    exit 1
fi

if [ -n "${HOME:-}" ] && [ "$destination_path" = "$home_path" ]; then
    echo "Refusing to copy directly to home directory: $destination" >&2
    exit 1
fi

case "$destination_path/" in
    "$source_path/"*)
        echo "Destination must not be inside the SDP output: $destination" >&2
        exit 1
        ;;
esac

case "$source_path/" in
    "$destination_path/"*)
        echo "Destination must not be an ancestor of the SDP output: $destination" >&2
        exit 1
        ;;
esac

if [ -e "$destination" ] || [ -L "$destination" ]; then
    if [ -d "$destination" ] && [ ! -L "$destination" ]; then
        if entries=$(ls -A -- "$destination" 2>/dev/null); then
            if [ -z "$entries" ]; then
                chmod u+rwx -- "$destination"
            elif [ "$force" -eq 1 ]; then
                find "$destination_path" -type d -exec chmod u+rwx -- {} \;
                rm -rf -- "$destination"
                mkdir -p -- "$destination"
            else
                echo "Destination already exists and is not an empty directory: $destination (pass --force to overwrite)" >&2
                exit 1
            fi
        elif [ "$force" -eq 1 ]; then
            find "$destination_path" -type d -exec chmod u+rwx -- {} \;
            rm -rf -- "$destination"
            mkdir -p -- "$destination"
        else
            echo "Destination already exists and cannot be inspected: $destination (pass --force to overwrite)" >&2
            exit 1
        fi
    elif [ "$force" -eq 1 ]; then
        rm -rf -- "$destination"
        mkdir -p -- "$destination"
    else
        echo "Destination already exists and is not an empty directory: $destination (pass --force to overwrite)" >&2
        exit 1
    fi
else
    if ! mkdir -p -- "$destination"; then
        echo "Could not create destination: $destination" >&2
        exit 1
    fi
fi

if ! cp -a -- "$source_dir/." "$destination"; then
    echo "Copy failed; the destination may contain an incomplete copy: $destination" >&2
    exit 1
fi

if ! find "$destination_path" \( -type d -o -type f \) -exec chmod u+w -- {} +; then
    echo "Failed to make the destination owner-writable: $destination" >&2
    exit 1
fi

echo "Copied QNX SDP to $destination_path"
