<!-- ----------------------------------------------------------------------------
  Copyright (c) 2026 Contributors to the Eclipse Foundation

  See the NOTICE file(s) distributed with this work for additional
  information regarding copyright ownership.

  This program and the accompanying materials are made available under the
  terms of the Apache License Version 2.0 which is available at
  https://www.apache.org/licenses/LICENSE-2.0.

  SPDX-License-Identifier: Apache-2.0
----------------------------------------------------------------------------- -->

# Configure credentials and license

Use this guide to configure myQNX credentials and activate a license before
building an SDP. For the host, account, and license requirements, see
[Overview](overview.md#requirements).

## Set up myQNX credentials

The QNX Software Center command-line interface (CLI) uses myQNX credentials
to download packages. To set up the credentials:

1. If `~/.netrc` doesn't exist, create an empty file with restricted access:

   ```sh
   (umask 077; touch ~/.netrc)
   ```

2. Restrict access to the file, including if it already existed:

   ```sh
   chmod 600 ~/.netrc
   ```

3. Add your credentials to `~/.netrc`:

   ```text
   machine qnx.com
   login LOGIN
   password PASSWORD
   ```

   Replace `LOGIN` and `PASSWORD` with your myQNX credentials. Don't commit
   this file.

Using `~/.netrc` is the recommended method. To pass credentials to the SDP
rule through environment variables instead, see
[Pass credentials to the rule](#pass-credentials-to-the-rule).

The root [`.bazelrc`](../.bazelrc) configures the supplied credential helper
for QNX downloads during builds. The helper and the SDP installation action
both use the `qnx.com` entry in `~/.netrc`. They also support separate
environment-variable pairs; see [Credential sources](reference.md#credential-sources).
The wrapper passes the password as a process argument, so it can be visible in
the host process list while the CLI runs. QNX also warns that the CLI saves
passwords passed on its command line in cleartext in its log file; see
[Using the QNX Software Center command line](https://www.qnx.com/developers/docs/qsc/com.qnx.doc.qsc.user_guide/topic/commandline_qsc.html).
Protect those logs.

## Activate the license key

If you already have QNX Software Center installed, you can activate your
license without a checkout of this repository. See QNX's
[license activation instructions](https://www.qnx.com/developers/docs/qsc/com.qnx.doc.qsc.user_guide/topic/manage_licenses.html).

For online activation, QNX requires myQNX authentication for operations that
contact its server. The following commands pass credentials directly to the
CLI; they don't use the SDP wrapper or its credential settings. The password
and license key can be visible in process arguments and command logs. QNX
Software Center also logs a command-line password in cleartext. Protect the
logs and avoid running these commands in an environment that records
arguments.

Run the following steps in a Bash shell from a checkout of this repository:

1. Enter your myQNX username into a shell variable:

   ```bash
   read -r -p "myQNX username: " QNX_USER
   ```

2. Enter your myQNX password into a shell variable:

   ```bash
   read -r -s -p "myQNX password: " QNX_PASSWORD; printf '\n'
   ```

3. Enter your license key into a shell variable:

   ```bash
   read -r -s -p "License key: " QNX_LICENSE_KEY; printf '\n'
   ```

   The password and key aren't echoed or placed directly in shell history.

4. Synchronize the local package metadata:

   ```sh
   bazel run \
     @qnx_softwarecentercli//:qnxsoftwarecenter/qnxsoftwarecenter_clt -- \
     -myqnx.user "$QNX_USER" -myqnx.password "$QNX_PASSWORD" -mirror
   ```

5. Add and activate the license key:

   ```sh
   bazel run \
     @qnx_softwarecentercli//:qnxsoftwarecenter/qnxsoftwarecenter_clt -- \
     -myqnx.user "$QNX_USER" -myqnx.password "$QNX_PASSWORD" \
     -addLicenseKey "$QNX_LICENSE_KEY"
   ```

6. Confirm that the CLI lists your key as activated:

   ```sh
   bazel run \
     @qnx_softwarecentercli//:qnxsoftwarecenter/qnxsoftwarecenter_clt -- \
     -listLicenseKeys
   ```

7. Remove the credentials and key from the shell variables:

   ```sh
   unset QNX_USER QNX_PASSWORD QNX_LICENSE_KEY
   ```

For other activation methods, see
[Using the QNX Software Center command line](https://www.qnx.com/developers/docs/qsc/com.qnx.doc.qsc.user_guide/topic/commandline_qsc.html).

By default, QNX Software Center stores licenses in `~/.qnx/license`. The
`qnx_sdp` rule doesn't provide an attribute to select a different license
location or copy licenses into its output. QNX Software Center supports
other locations; see
[Configure the default location of the license directory](https://www.qnx.com/developers/docs/qsc/com.qnx.doc.qsc.user_guide/topic/configure_default_location.html).
If other QNX tools require a license at another path, configure that
separately for those tools.

## Pass credentials to the rule

As an alternative to `~/.netrc` for SDP installation, make both
`MYQNX_USER` and `MYQNX_PASSWORD` available in your environment, then
forward them to the action:

```sh
bazel build --action_env=MYQNX_USER --action_env=MYQNX_PASSWORD //:qnx_sdp_805
```

Set both variables or neither. With these action variables, credentials appear
in the Bazel action command line and can be exposed in logs or remote execution
records. Prefer `~/.netrc` when the action can access it. Never commit
credentials.

These variables configure the SDP installation action, not the download
credential helper or the direct CLI commands used for license activation.
See [Credential sources](reference.md#credential-sources) for the helper's
settings.

After configuration, see [Build an SDP and use the output](build.md).
