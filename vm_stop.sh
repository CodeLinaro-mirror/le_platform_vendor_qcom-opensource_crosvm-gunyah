#!/bin/sh
# Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
# SPDX-License-Identifier: BSD-3-Clause-Clear

# VMID comes from the service Environment settings; MAINPID is supplied by
# systemd for ExecStop. KEY and TimeoutShutdownSec default below and may be
# overridden per product via Environment=. Note: the coupled TimeoutStopSec is
# a systemd unit directive and must stay in the .service file.
if [ -z "${VMID:-}" ]; then
    (printf '<3>vm_stop.sh: VMID is empty, cannot request shutdown\n' > /dev/kmsg) 2>/dev/null || :
    exit 1
fi

if [ -z "${MAINPID:-}" ]; then
    # If MAINPID is empty, qcrosvm has already exited (e.g. it reboots from
    # shell before systemd could record its PID) — skip vm_powerctl entirely
    # instead of calling it with an invalid/empty -p argument. Logging is
    # best-effort and must not turn this successful no-op into a stop failure.
    (printf '<5>vm_stop.sh: VMID=%s MAINPID empty, qcrosvm already exited, skipping vm_powerctl\n' \
        "${VMID:-unknown}" > /dev/kmsg) 2>/dev/null || :
    exit 0
fi

# exec preserves the utility's exit status and keeps systemd timeout/signal
# handling attached to the process performing the shutdown request and wait.
exec /usr/bin/vm_powerctl -v "${VMID}" -k "${KEY:-shutdown}" \
    -t "${TimeoutShutdownSec:-60}" -p "${MAINPID}"
