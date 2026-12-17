<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# Build an SDP and use the output

Use this guide to build a bundled SDP target or declare your own target in
another Bazel module. Before you begin, complete
[Configure credentials and license](configure.md).

If you use environment variables instead of `~/.netrc` for SDP installation,
make sure both `MYQNX_USER` and `MYQNX_PASSWORD` are exported and pass both
`--action_env` flags on every SDP build command, as shown in
[Pass credentials to the rule](configure.md#pass-credentials-to-the-rule).
Alternatively, add these lines to your user Bazel configuration file
(`~/.bazelrc` on Linux):

```text
build --action_env=MYQNX_USER
build --action_env=MYQNX_PASSWORD
```

These settings forward the variables for Bazel builds; keep their values in
your environment, not in the configuration file. See the linked credentials
guide for exposure risks and the separate installer-download credentials.

**Caution:** The rule enables `clean_install` by default. QNX warns that
`-cleanInstall` deletes all files in the active installation. See
[Rule attributes](reference.md#rule-attributes).

## Build a bundled SDP target

Run these steps from the root of this repository:

1. Build the target for the SDP version you need:

   ```sh
   bazel build //:qnx_sdp_805
   ```

   This target builds SDP 8.0.5. For SDP 8.0.6, use
   `bazel build //:qnx_sdp_806`. If you build behind an HTTP/HTTPS proxy, see
   [Build behind an HTTP/HTTPS proxy](#build-behind-an-httphttps-proxy).

2. Confirm that Bazel reports a successful build and that the output contains
   the SDP directories and generated `BUILD.bazel` and `REPO.bazel` files:

   ```sh
   ls bazel-bin/qnx_sdp_805/BUILD.bazel \
      bazel-bin/qnx_sdp_805/REPO.bazel \
      bazel-bin/qnx_sdp_805/host \
      bazel-bin/qnx_sdp_805/target
   ```

   For SDP 8.0.6, use `bazel-bin/qnx_sdp_806/` instead. If the CLI isn't
   cached, Bazel downloads and installs it. When the SDP action runs, it
   downloads and installs the SDP. The CLI installer has a five-minute
   timeout. Bazel may reuse cached outputs on subsequent builds.

## Build from another module

If you have another Bzlmod-enabled project, you can declare your own SDP target.
These steps use the published module version 0.1.0, with an optional local
checkout override. To build a bundled target instead, complete steps 1
through 6, then see
[Use a bundled target from another module](#use-a-bundled-target-from-another-module).

1. In the root module's `MODULE.bazel`, add the dependency:

   ```starlark
   bazel_dep(name = "score_qnx_sdp", version = "0.1.0")
   ```

2. Optional: To use a local checkout, add an override to the same
   `MODULE.bazel`:

   ```starlark
   local_path_override(
       module_name = "score_qnx_sdp",
       path = "QNX_SDP_CHECKOUT",
   )
   ```

   Replace `QNX_SDP_CHECKOUT` with the path to this repository, relative to
   your module root or an absolute path.

3. Add the registries to the root module's `.bazelrc`:

   ```text
   common --registry=https://raw.githubusercontent.com/eclipse-score/bazel_registry/main/
   common --registry=https://bcr.bazel.build
   ```

4. If QNX requires authentication to download the installer, copy
   [`tools/qnx_credential_helper.py`](../tools/qnx_credential_helper.py) into
   your project.

5. If you copied the helper, make it executable:

   ```sh
   chmod +x "HELPER_PATH"
   ```

   Replace `HELPER_PATH` with the helper's path relative to the project root.

6. If you copied the helper, add its path to the project's `.bazelrc`:

   ```text
   common --credential_helper="*.qnx.com=%workspace%/HELPER_PATH"
   ```

   Replace `HELPER_PATH` with the helper's path relative to the project root.
   The checkout's `.bazelrc` doesn't apply to your project automatically.

7. In a `BUILD.bazel` file at your module root, declare the target:

   ```starlark
   load("@score_qnx_sdp//rules:qnx_sdp.bzl", "qnx_sdp")

   qnx_sdp(
       name = "qnx_sdp",
       sdp_version = "8.0.5",
   )
   ```

   To select the other bundled version, set `sdp_version = "8.0.6"`.
   The module declares the Software Center repository; you don't need to
   declare it in your project.

8. From your project root, build the target:

   ```sh
   bazel build //:qnx_sdp
   ```

   Confirm that Bazel succeeds and that `bazel-bin/qnx_sdp/` contains the SDP
   directories `host/` and `target/` and the generated `BUILD.bazel` and
   `REPO.bazel` files. The output directory is named after the target.

## Use a bundled target from another module

After you configure the dependency, registries, and any required credential
helper as described in [Build from another module](#build-from-another-module),
run the following command from your project root:

```sh
bazel build @score_qnx_sdp//:qnx_sdp_805
```

For SDP 8.0.6, use `@score_qnx_sdp//:qnx_sdp_806` instead. Bazel reports
the output directory after a successful build. It contains `host/`, `target/`,
`BUILD.bazel`, and `REPO.bazel`.

## Build behind an HTTP/HTTPS proxy

When `use_proxy` is `False` (the default, including for the bundled targets),
`qnx_sdp` reads `http_proxy`, `https_proxy`, and `no_proxy` from Bazel's
`default_shell_env` and passes them to QNX Software Center.

Pass each variable with an explicit `=VALUE` via `--action_env`:

```sh
bazel build \
  --action_env=http_proxy="$http_proxy" \
  --action_env=https_proxy="$https_proxy" \
  --action_env=no_proxy="$no_proxy" \
  //:qnx_sdp_805
```

If your proxy address is static, you can add explicit values to your user
Bazel configuration file (`~/.bazelrc` on Linux) instead of passing flags on
every command:

```text
build --action_env=http_proxy=http://PROXY_HOST:PROXY_PORT
build --action_env=https_proxy=http://PROXY_HOST:PROXY_PORT
build --action_env=no_proxy=127.0.0.1,localhost
```

## Use the output

The output is a Bazel tree artifact, not a source directory. Bazel can remove
it when outputs are cleaned. To build and copy the bundled SDP 8.0.5 output to
a stable location, run:

```sh
bazel run //:copy_qnx_sdp -- "DESTINATION"
```

Replace `DESTINATION` with a path that doesn't exist; its parent directory must
exist. Relative paths are resolved from the directory where you run Bazel.
The script follows symbolic links and copies their contents, including
targets outside the output directory, so the copy doesn't depend on those
links. It makes the copied files and directories writable by their owner,
while retaining their other permissions. The copy fails for dangling or cyclic
links and may leave an incomplete destination. For other SDP targets, copy
their output separately.

Follow QNX license terms when distributing an SDP.
For a packaging example, see [`tests/BUILD`](../tests/BUILD).

For rule options and output metadata, see [References](reference.md). If a
build fails, see [Troubleshooting](troubleshooting.md).
