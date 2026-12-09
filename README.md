<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# score_qnx_sdp

Use `score_qnx_sdp` to build a QNX Software Development Platform (SDP)
package locally with Bazel. The module uses QNX Software Center to produce
an SDP directory artifact.

## Documentation

To build an SDP, follow these guides in order:

1. Read the [overview](docs/overview.md) for requirements and how to request
   a QNX license.
2. [Configure credentials and license](docs/configure.md).
3. [Build an SDP and use the output](docs/build.md), either from this
   repository or another Bazel module.

If you encounter an error, see [Troubleshooting](docs/troubleshooting.md).
For rule options and credential sources, see [References](docs/reference.md).
