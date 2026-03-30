# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **SNMP configuration and deployment automation system** for the OpenNMS network management platform. It automates the remote installation, configuration, and verification of the SNMP daemon on Linux hosts, then registers SNMP settings in OpenNMS via its REST API.

## Running Scripts

No build step is required. Scripts are executed directly:

```bash
# Initial discovery phase — detect OS, package manager, SNMP state
./bin/preprocess.sh <csvid>

# Main phase — install/configure SNMP, update OpenNMS
./bin/process.sh <csvid>

# SSH-only workflows
./bin/processOnlyWithSsh.sh <csvid>
./bin/processLinuxWithSsh.sh

# Windows SNMP detection
./bin/processWindowsWithSnmp.sh

# Execute arbitrary commands on a CSV host list
./bin/execCommandCsv.sh <csvid> <commands>

# Query and verify SNMP config in OpenNMS
./bin/getOnmsSnmpConfig.sh
```

**Dependencies:** `bash`, `expect` (for `sshexec`), `ssh`, `snmpwalk`, `psql`, `curl`.

## Architecture

### Workflow

```
Input CSV (hostname;ip)
  → preprocess.sh       # discovery: OS, pkg manager, SNMP status
    → process.sh        # install snmpd, configure community, open firewall
      → OpenNMS REST API  # register SNMP config per IP
        → snmpwalk       # verify connectivity
          → Output CSV   # result status per host
```

### Core Components

| File | Role |
|------|------|
| `bin/sshexec` | Expect script — the SSH execution engine. Reads credentials from `~/.cloginrc`, runs comma-separated commands on remote hosts with optional sudo. |
| `bin/preprocess.sh` | Discovery phase: SSH into each host, detect OS, package manager (`apt`/`yum`/`dnf`), firewall, and SNMP state. |
| `bin/process.sh` | Main phase: installs `snmpd`, writes `/etc/snmp/snmpd.conf`, configures firewall, calls OpenNMS REST API, verifies with `snmpwalk`. |
| `bin/execCommandCsv.sh` | Generic executor: parses a CSV of hosts and runs arbitrary commands via `sshexec`. |
| `bin/getOnmsSnmpConfig.sh` | Queries the OpenNMS REST API for an IP's SNMP config and optionally validates with a test walk. |

### Key Infrastructure Endpoints

- **OpenNMS REST API:** `http://10.63.10.129:8980/opennms/rest/snmpConfig/`
- **OpenNMS PostgreSQL DB:** `10.63.20.216`
- **SNMP community string:** `comune`
- **Monitoring source IP:** `10.63.10.129`

### SSH Credential Lookup

`sshexec` reads credentials from `~/.cloginrc` (RANCID format). Each host entry specifies `add user`, `add password`, and `add method`. If no entry is found, it falls back to hardcoded defaults.

### `bin/archived/`

Legacy scripts for per-package-manager and per-service tasks that were superseded by the more generic scripts in `bin/`. Do not modify these; they are kept for historical reference.