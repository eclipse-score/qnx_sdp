<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# Overview

This documentation helps you prepare QNX access and build a QNX Software
Development Platform (SDP) package locally with Bazel, either from this
repository or another Bazel module. It doesn't cover configuring a C/C++
toolchain or running QNX binaries.

`score_qnx_sdp` downloads and installs the QNX Software Center command-line
interface (CLI). The `qnx_sdp` rule uses the CLI to install an SDP baseline
and a patchset into a Bazel directory artifact. By default, the rule adds
`BUILD.bazel` and an empty `REPO.bazel` file to that directory. You can use
the output as an input to other Bazel rules or package it for later use.

The repository includes patchsets and targets for SDP 8.0.5 and 8.0.6. The
rule defaults to 8.0.5. The installer accepts QNX Software Center license
terms on behalf of the person running the build; make sure you are entitled
to accept them.

## Requirements

You need the following before building an SDP:

- An x86_64 Linux host with Bazel. This module uses Bazel 8.8.2, as specified in
  [`.bazelversion`](../.bazelversion).
- Python 3 available as `python3` on `PATH` when using the supplied QNX
  credential helper.
- Network access to `qnx.com` and its subdomains, `raw.githubusercontent.com`,
  `bcr.bazel.build`, and `github.com`. Bazel registry dependencies can require
  additional download hosts.
- A myQNX account and a QNX license covering the baseline and packages in the
  selected patchset. For a free license, see
  [Request a QNX Everywhere license](#request-a-qnx-everywhere-license).
- A checkout of this repository if you build its targets from the repository
  root or follow the command-line activation example. You can instead use the
  published module from another project and activate your license using an
  existing QNX Software Center installation. See
  [Build from another module](build.md#build-from-another-module) and
  [Activate the license key](configure.md#activate-the-license-key).

## Request a QNX Everywhere license

These steps apply to eligible participants using the free QNX Everywhere
license for non-commercial use. Check the [eligibility requirements and
terms](https://www.qnx.com/products/everywhere/) first. If you have a
commercial license, use your license key when you
[activate the license](configure.md#activate-the-license-key).

1. Create or sign in to a myQNX account on the
   [QNX Everywhere license page](https://www.qnx.com/products/everywhere/).
2. Complete the license request on that page.
3. After QNX notifies you that the license is available, accept it in the
   [myQNX License Manager](https://www.qnx.com/account/dashboard/). See QNX's
   [license request instructions](https://qnx.github.io/codelabs/get-non-commercial-qnx-license/index.html).
4. Deploy the license in the myQNX License Manager.
5. Open [your account's products page](https://www.qnx.com/account/index.html#products).
6. Copy the license key from the registered products.

## Documentation

Follow these guides to configure access and build an SDP:

1. [Configure credentials and license](configure.md).
2. [Build an SDP and use the output](build.md).

For details and help, see [Troubleshooting](troubleshooting.md) and
[References](reference.md).
