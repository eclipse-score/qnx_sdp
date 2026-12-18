<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# References

Use this reference to look up SDP rule attributes, credential sources, and
implementation files. For setup instructions, see
[Configure credentials and license](configure.md).

## Rule attributes

The public `qnx_sdp` rule accepts these attributes in addition to the usual
Bazel target attributes:

| Attribute | Default | Description |
| --- | --- | --- |
| `sdp_version` | `"8.0.5"` | Selects the bundled patchset for the SDP version unless `patchset` is set. |
| `patchset` | None | Label of a patchset file to use instead of a bundled patchset. |
| `baseline` | `"qnx800"` | Baseline passed to QNX Software Center. |
| `clean_install` | `True` | Passes `-cleanInstall` to remove an existing baseline installation and its files. |
| `use_proxy` | `False` | Enables explicit QNX Software Center proxy flags (`proxy_host`, `proxy_port`), overriding proxy environment variables. |
| `proxy_host` | `"localhost"` | Proxy host, used when `use_proxy` is true. |
| `proxy_port` | `"8080"` | Proxy port as a string, used when `use_proxy` is true. |
| `set_build_file` | `True` | Copies the BUILD template to the SDP root as `BUILD.bazel` and creates an empty `REPO.bazel` alongside it. |

When `use_proxy` is `False`, the rule reads lowercase `http_proxy`,
`https_proxy`, and `no_proxy` from `ctx.configuration.default_shell_env` and
passes them to QNX Software Center. Pass them with explicit values via
`--action_env=KEY=VALUE` (for example, `--action_env=https_proxy="$https_proxy"`).
See
[Build behind an HTTP/HTTPS proxy](build.md#build-behind-an-httphttps-proxy).

QNX warns that `-cleanInstall` deletes all files in the active installation.
See the [QNX Software Center command-line reference](https://www.qnx.com/developers/docs/qsc/com.qnx.doc.qsc.user_guide/topic/commandline_qsc.html).

For each SDP version, the rule selects the highest numbered
`patchset_N.plist` in [`patchsets/`](../patchsets). If you supply `patchset`,
you are responsible for choosing a patchset that matches `sdp_version`.
The generated BUILD file and its exact filegroups are defined in
[`templates/sdp/BUILD.template`](../templates/sdp/BUILD.template).

The rule returns the SDP directory in `DefaultInfo` and exposes
`sdp_version` and `patchset` as `rules_pkg` package variables. The latter is
the selected patchset's filename without `.plist`. For a packaging example,
see [`tests/BUILD`](../tests/BUILD).

## Credential sources

The two credential mechanisms are independent:

| Purpose | First choice | Fallback |
| --- | --- | --- |
| Authenticate QNX downloads through the credential helper | `SCORE_QNX_USER` and `SCORE_QNX_PASSWORD` | `qnx.com` entry in `~/.netrc` |
| Install the SDP through the wrapper | `MYQNX_USER` and `MYQNX_PASSWORD` passed to the action | `qnx.com` entry in `~/.netrc` |

Set both variables in a pair or neither. For setup and the action environment
command, see [Pass credentials to the rule](configure.md#pass-credentials-to-the-rule).

## Source files

For implementation details, see the following files:

- [`BUILD.bazel`](../BUILD.bazel): bundled targets.
- [`MODULE.bazel`](../MODULE.bazel): module dependencies and pinned CLI installer.
- [`versions.bzl`](../versions.bzl): bundled QNX SDP version list.
- [`rules/qnx_sdp.bzl`](../rules/qnx_sdp.bzl): SDP rule and patchset selection.
- [`rules/qnx_softwarecentercli.bzl`](../rules/qnx_softwarecentercli.bzl):
  installer repository rule.
- [`tools/qnx_software_center_wrapper.py`](../tools/qnx_software_center_wrapper.py):
  installation wrapper.
- [`tools/qnx_credential_helper.py`](../tools/qnx_credential_helper.py):
  Bazel download credential helper.
- [`tools/sdp_copy.sh`](../tools/sdp_copy.sh): helper script used by
  `//:copy_qnx_sdp_805` and `//:copy_qnx_sdp_806` to copy SDP outputs.
- [`tools/sdp_copy_test.sh`](../tools/sdp_copy_test.sh): unit tests for
  `tools/sdp_copy.sh`.
