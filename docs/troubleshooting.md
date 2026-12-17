<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# Troubleshooting

Use this guide to diagnose common errors while configuring access, building an
SDP, or maintaining this repository. For the setup procedure, see
[Configure credentials and license](configure.md) and
[Build an SDP and use the output](build.md).

## Troubleshoot SDP builds

The following table maps symptoms to checks:

| Symptom | Check |
| --- | --- |
| `No myQNX credentials` | Add a complete `qnx.com` entry to `~/.netrc` or forward both `MYQNX_*` variables. Check that the build action can access the file. See [Set up myQNX credentials](configure.md#set-up-myqnx-credentials). |
| `--user and --password must be given together` | Forward both `MYQNX_USER` and `MYQNX_PASSWORD`, or neither. See [Pass credentials to the rule](configure.md#pass-credentials-to-the-rule). |
| `No patchset found for SDP version` | Select 8.0.5 or 8.0.6, or provide an explicit `patchset` for your version. |
| Installation reports an authentication or license error | Check the entitlements in your [QNX account](https://www.qnx.com/account/index.html#products) and [activate the license](configure.md#activate-the-license-key). |
| A QNX tool reports a missing license | Check that the activated license is available at the path configured for that tool. The SDP rule doesn't copy the license into its output; see [Activate the license key](configure.md#activate-the-license-key). |
| Installer download fails with 401, 403, or a checksum mismatch | Check download access and the credential helper. QNX can return a login page instead of the installer; don't replace the expected checksum with a checksum of that page. See [Build from another module](build.md#build-from-another-module) for helper setup. |
| The installer or CLI can't reach the network | Check network access and proxy settings. Pass proxy variables via `--action_env=https_proxy="$https_proxy"` (see [Build behind an HTTP/HTTPS proxy](build.md#build-behind-an-httphttps-proxy)), or set `use_proxy`, `proxy_host`, and `proxy_port` on the rule explicitly. |
| Module resolution fails | Check network access and the registry configuration in [Build from another module](build.md#build-from-another-module). |

## Troubleshoot the installer and credential helper

The following table covers errors from the installer and credential helper:

| Symptom | Check |
| --- | --- |
| `Failed to extract QNX Software Center` | Check the reported installer output and available disk space. Confirm that the download is the Linux `.run` installer. |
| Installer setup reaches the 300-second timeout | Check disk and network access, then retry. Contributors can adjust the timeout in [`rules/qnx_softwarecentercli.bzl`](../rules/qnx_softwarecentercli.bzl) if needed. |
| Installer download checksum doesn't match | Check download authentication and confirm that the response is the installer, not an error page. Contributors can compare the installer's `sha256sum` with `sha256` in [`MODULE.bazel`](../MODULE.bazel); don't use the checksum of an error page. |
| Wrapper reports `failed to run` for the installer | Check that the installer path exists and is executable, then try [refetching the installer](#refetch-the-installer). |
| `URI must use HTTPS` | Use an HTTPS URL on `qnx.com` or one of its subdomains. |
| `Unsupported domain` | Check the requested hostname and credential-helper scope. The helper accepts only `qnx.com` and its subdomains. |
| `Failed getting credentials from environment or .netrc` | Provide both `SCORE_QNX_USER` and `SCORE_QNX_PASSWORD`, or a complete `qnx.com` entry in `~/.netrc`. Check that the helper is executable. See [Credential sources](reference.md#credential-sources). |
| `Failed to get myQNX cookie from login page` | Check your credentials and QNX account access; confirm you can sign in to qnx.com. |

## Update a stale lockfile

If the `bzlmod-lock` continuous integration (CI) check fails because
`MODULE.bazel.lock` is stale, run the following command from this repository's
root:

```sh
bazel mod deps --lockfile_mode=update
```

Review and commit the updated lockfile.

## Refetch the installer

To force Bazel to fetch the installer repository again, run this command from
the root of this repository:

```sh
bazel fetch --force @qnx_softwarecentercli//:installer \
  '--credential_helper=*.qnx.com=%workspace%/tools/qnx_credential_helper.py'
```

The credential helper flag is explicit because the root `.bazelrc` configures
it for builds. A refetch can still use Bazel's download cache. After the fetch
succeeds, retry the build.

As a last resort, `bazel clean --expunge` removes the entire Bazel output
base and stops its server. This deletes build outputs and affects other work
using that output base; preserve any needed outputs and rebuild affected
targets afterward.

For option defaults and credential precedence, see [References](reference.md).
