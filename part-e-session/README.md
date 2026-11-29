
# Part E — Session-Aware Command Restrictions

**Owner:** Jawad Kotaich

**Status:** Implemented and functionally verified.

## Objective

Extend the Part D eBPF LSM implementation to support
global and SSH-only command execution restrictions.

## Tested environment

- Ubuntu 24.04.4 LTS
- Kernel: 7.0.0-43-generic
- Architecture: ARM64 (aarch64)
- Hostname: JawadKotaich
- Normal user UID: 1000
- BPF LSM enabled through GRUB

## Prerequisites

Complete the environment configuration described in
../part-d-ebpf/README.md.

Install the additional dependencies:

```bash
sudo apt update
sudo apt install -y openssh-server openssh-client tmux psmisc
```

Start the SSH server:

```bash
sudo systemctl start ssh
systemctl is-active ssh
```

## Implementation files

- blockcmd.bpf.c: Session-aware eBPF LSM program.
- loader.c: Userspace loader and rule parser.
- policy.h: Shared rule and map definitions.
- Makefile: Automated build configuration.

The original Part D implementation remains unchanged
in the part-d-ebpf directory.

## Policy representation

The BPF hash map uses executable names as keys and
32-bit rule values.

| Value | Rule | Meaning |
| --- | --- | --- |
| 1 | RULE_GLOBAL | Block in all sessions |
| 2 | RULE_SSH | Block only when an SSH ancestor is detected |

The loader accepts plain command names for global rules
and command:ssh for SSH-only rules.

For example, wget:ssh is stored as the key wget
with value 2.

## Session detection

The is_ssh_session() function:

1. Retrieves the current kernel task.
2. Follows the real_parent pointer.
3. Reads each ancestor's comm field.
4. Checks for an exact match with sshd or sshd-session.
5. Returns 1 when an SSH ancestor is found.
6. Returns 0 when the traversal terminates without a match.

Traversal is limited to 32 ancestors.

Global rules do not require ancestry traversal.
UID 0 remains exempt from both rule types.

Previous BPF LSM denial decisions are preserved.

## Build

From the part-e-session directory:

```bash
make clean
make
```

## Load the session-aware policy

Ensure that no Part D loader is active.

```bash
sudo ./build/loader ping wget:ssh nmap curl
```

Alternatively, use the shared session policy:

```bash
sudo ./build/loader $(cat ../config/session-rules.txt)
```

Keep the loader running throughout the tests.

## Local session testing

Open another local Ubuntu terminal:

```bash
hostname
id
echo "$SSH_CONNECTION"
pstree -s -p $$
wget --version
ping -c 1 127.0.0.1
nmap --version
curl --version
ls
```

wget is allowed, while ping, nmap and curl are denied.
Unlisted commands execute normally.

## SSH session testing

Connect to the VM through its loopback interface:

```bash
ssh jawad-kotaich@localhost
```

Inside the SSH session:

```bash
hostname
id
echo "$SSH_CONNECTION"
pstree -s -p $$
wget --version
ping -c 1 127.0.0.1
nmap --version
curl --version
ls
```

All four restricted commands are denied.

## Root exemption

Inside SSH:

```bash
sudo id
sudo wget --version
sudo ping -c 1 127.0.0.1
sudo nmap --version
sudo curl --version
```

All four commands execute successfully as root.

## Map inspection

```bash
sudo bpftool prog show name block_command
sudo bpftool map show name blocked
sudo bpftool map dump name blocked
```

The map contains wget with value 2 and the remaining
three commands with value 1.

## Denial logging

```bash
sudo bpftool prog tracelog
```

Example observed log entries:

blockcmd: denied uid=1000 cmd=wget scope=2
blockcmd: denied uid=1000 cmd=ping scope=1
blockcmd: denied uid=1000 cmd=nmap scope=1
blockcmd: denied uid=1000 cmd=curl scope=1

## tmux experiment

Start a dedicated tmux session inside SSH:

```bash
tmux -L cmps240-part-e new-session -s part-e-test
```

Inspect the process ancestry and test the policy:

```bash
hostname
id
echo "$SSH_CONNECTION"
echo "$TMUX"
pstree -s -p $$
wget --version
echo "Exit status: $?"
ping -c 1 127.0.0.1
nmap --version
curl --version
```

Observed ancestry before tmux:

systemd(1) -> sshd(4775) -> sshd(5296)
-> sshd(5376) -> bash(5377)

Observed ancestry inside tmux:

systemd(1) -> tmux server(7860) -> bash(7861)

The tmux server was reparented to PID 1.
The shell no longer had an SSH daemon in its ancestry.

wget executed successfully with exit status 0.
All three globally restricted commands remained blocked.

After exiting tmux and returning to the original SSH
shell, wget was denied again.

## Experimental results

| Command | Local | SSH | tmux inside SSH | Root over SSH |
| --- | --- | --- | --- | --- |
| wget | Allowed | Blocked | Allowed | Allowed |
| ping | Blocked | Blocked | Blocked | Allowed |
| nmap | Blocked | Blocked | Blocked | Allowed |
| curl | Blocked | Blocked | Blocked | Allowed |

## Limitations and possible improvements

Process ancestry does not reliably preserve the origin
of a session after reparenting.

A stronger design could use a trusted session security
label or controlled cgroup that persists across process
creation, execution and reparenting.

Shared terminal servers would require appropriate
session isolation or policy enforcement.

The SSH_CONNECTION environment variable alone is not
a trustworthy security identifier.

Additional limitations include the 32-ancestor traversal
limit, mutable task names, failed kernel memory reads,
and the executable-name matching limitations inherited
from Part D.

The proposed improvements are not implemented.

## Part D compatibility test

Stop the session-aware loader with Ctrl+C.

Load the original global blocklist using Part E:

```bash
sudo ./build/loader $(cat ../config/baseline-blocklist.txt)
```

From the local terminal:

```bash
id
ping -c 1 127.0.0.1
wget --version
nmap --version
curl --version
ls
```

All four restricted commands were denied.
The unlisted ls command executed successfully.

## Detachment

Press Ctrl+C in the loader terminal.

Verify detachment:

```bash
sudo bpftool prog show name block_command
```

## Verification summary

| Test | Result |
| --- | --- |
| Compilation | PASS |
| Kernel verification and attachment | PASS |
| Global and SSH-only rule parsing | PASS |
| Local session restrictions | PASS |
| SSH session restrictions | PASS |
| Root exemption | PASS |
| Hash map inspection | PASS |
| Denial logging | PASS |
| tmux limitation demonstration | PASS |
| Return to original SSH session | PASS |
| Part D policy regression | PASS |

## Evidence

[Part E verification screenshots](../evidence/person2/E/)
