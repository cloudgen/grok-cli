**file**: docs/requirements/requirement-hosts-number-lists.md  
**Status**: Active (Version 1.0.4)  
**Area**: backup  
**Key**: `requirement-hosts-number-lists`  
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement is the **hosts number list** Single Source of Truth for grok-cli. When a sync verb asks for a remote host on a terminal, it shows one numbered list and still accepts a host the operator types.

The list is built from three sources, in this order, with no duplicate host:

1. The operating-system hosts file for this computer.
2. This login’s OpenSSH client config (`~/.ssh/config`).
3. Hosts already used by a sync verb (the persistence file, then the preferred remote when that leaf holds a host that is not already listed).

The displayed rows are domain names only, sorted A to Z. An IPv4 address from any source is not a row. A typed or argv address is still accepted and stored.

Operational copy, sudo, and session rules stay in **`requirement-grok-auth-backup`**. The persistence directory shape stays in **`requirement-shell-cli-storage`**.

### 1.1 Human-facing

**In one sentence:** when grok-cli asks which computer to sync with, it shows a numbered list of domain names it already knows, in alphabetical order, and you can still type a name or an address that is not on the list.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | Pick a number, or type a host | `1` or `198.51.100.8` or `0` then a new name |
| The other role | The hosts file and `~/.ssh/config` on this computer supply names | `/etc/hosts`, `~/.ssh/config` |
| Not this file | How `scp` copies `auth.*`, or when a logged-in pull is skipped | `requirement-grok-auth-backup` |

| Includes | Excludes |
|----------|----------|
| Numbered domain list, A to Z, row **0** to type a host, deduplicated history file | An IPv4 address as a row; printing tokens; following ssh `Include`; writing `/etc/hosts` |

| Surface | What you open | What for |
|---------|---------------|----------|
| OS hosts file | names and addresses of computers | first part of the list |
| `~/.ssh/config` | `Host` / `HostName` | second part of the list |
| `~/.local/grok-cli/sync-hosts` | one host per line | remembered sync hosts |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Pick a known computer | That row’s host is the remote host | the row number |
| Use a computer that is not listed | The text is the host (or `user@host` when the verb asks for a remote spec) | the host, or `0` and then the host |
| Sync again later | That host is on the list once | the same host |

---

## 2. Core Rules / Requirements (Mandatory)

### 2.1 Which verbs

These verbs **MUST** use this list when they ask for a host on a TTY and they have no host operand:

| Verb | What the list fills | Still accepts outside the list |
|------|---------------------|--------------------------------|
| `sync-auth-from-remote` | the remote SPEC host (a typed `user@host` stays a SPEC) | yes |
| `sync-auth-to-remote` | the remote SPEC host (same) | yes |
| `sync-to-remote` | each remote host; the user question stays its own prompt | yes |

`--json`, `--quiet`, and a process that is not a TTY **MUST NOT** print the list and **MUST NOT** wait for a choice. Missing operands in those modes stay fail-closed under **`requirement-grok-auth-backup`**.

The read **MUST** stay in the current shell. **MUST NOT** capture it with `$(...)`.

### 2.2 Operating-system hosts file

| Host | Path |
|------|------|
| Linux, macOS, and any host that is not Windows, Git Bash, MSYS, Cygwin, or Termux | `/etc/hosts` |
| Termux | `${PREFIX}/etc/hosts` when `PREFIX` is set and that file is readable. Otherwise `/etc/hosts`. Android `/etc/hosts` is loopback or a `0.0.0.0` block list and **MUST NOT** be the list when the prefix file is readable |
| Git Bash, MSYS, or Cygwin | `/etc/hosts` when that file is readable; otherwise `$SYSTEMROOT/System32/drivers/etc/hosts` (a `C:\Windows` root **MAY** be read as `/c/Windows/System32/drivers/etc/hosts`) |
| Windows cmd (`OS=Windows_NT`, not Git Bash / Cygwin / WSL) | `%SystemRoot%\System32\drivers\etc\hosts` |

Termux detect for this path is `TERMUX_VERSION`, `GROK_CLI_HOST_OVERRIDE=termux`, `PREFIX` with a readable `${PREFIX}/etc/hosts` (unless `GROK_CLI_HOST_OVERRIDE` is `multiuser`, `gitbash`, or `windows-cmd`), or `util_uname` reporting Android. The well-known test-purpose switch `--uname-a` that contains `Android` **MUST** select the prefix file. `GROK_CLI_HOST_OVERRIDE=multiuser` **MUST NOT** hide that switch. **MUST NOT** hard-code a Termux app-files root. **MUST NOT** call `uname` when `PREFIX` is unset or `${PREFIX}/etc/hosts` is missing.

Tests **MAY** set `GROK_CLI_HOSTS_FILE` to a fixture path. When that variable is set and non-empty, and `--rc-root` is absent, it **MUST** be the only hosts file read.

A missing or unreadable file **MUST** contribute no rows. It **MUST NOT** fail the sync.

Parse rules:

1. Strip a `#` comment and surrounding space. Blank lines contribute nothing.
2. A hosts line is an address, then names. The first token is the address.
3. When that address is loopback, or is not an IPv4 address (including an IPv6 address), the line contributes no rows. Names on that line are not computers. A block list of `0.0.0.0 name` **MUST NOT** become the numbered list and **MUST NOT** stall the prompt.
4. When the address is an IPv4 address that is not loopback, each later name that is a domain name **MAY** be a row. The address itself **MUST NOT** be a row. A later token that is an IPv4 address **MUST NOT** be a row. A domain name is a hostname `gc_host_is_dns` accepts (it contains a letter). A single label such as `box` is a domain name. An IPv4 address is not.
5. **MUST NOT** list loopback: `127.0.0.0/8`, `0.0.0.0`, `255.255.255.255`, `localhost`, `localhost.localdomain`, `broadcasthost`, `ip6-localhost`, `ip6-loopback`, `ip6-allnodes`, `ip6-allrouters`.
6. The hosts-file part of the list **MUST** stop at **64** domain rows. Later hosts-file names are omitted. `~/.ssh/config` and sync history are not part of that cap. A typed host, including an IPv4 address, still works.
7. Reading the hosts file **MUST NOT** fork a text filter per line. When `awk` is on `PATH`, one `awk` pass **MAY** drop loopback lines and stop after **64** lines that carry a name. An address-only line is not one of those lines. Without `awk`, the shell loop does the same job. A file of a hundred thousand `0.0.0.0 name` lines **MUST** still reach the choice prompt.

The Core suite **MUST** point `GROK_CLI_HOSTS_FILE` at a fixture for every case except the Termux host-config case. That case passes `--rc-root` (a tmp folder), `--uname-s Linux`, and `--uname-a` with `Android` in the line. `--rc-root` wins over `GROK_CLI_HOSTS_FILE` and `GROK_CLI_SSH_CONFIG`. `GROK_CLI_HOST_OVERRIDE=multiuser` **MUST NOT** hide `--uname-a`. The fixture holds `usr/etc/hosts` (Termux prefix hosts), `etc/hosts` (Android hosts), and `.ssh/config` (the host config). It **MUST NOT** read the computer’s live hosts file or live `~/.ssh/config`. On Termux the live `/etc/hosts` is often a block list large enough to miss the suite’s PTY bound.

When `--rc-root DIR` is set:

| File under `DIR` | Role |
|------------------|------|
| `usr/etc/hosts` | Termux `${PREFIX}/etc/hosts` when `--uname-a` contains `Android` and this file is readable |
| `etc/hosts` | Hosts file for every other `--rc-root` run, and the fallback when the prefix file is missing |
| `.ssh/config` | This run’s ssh client config |

A `Host` line in that config is a row. `Host *` is not. `HostName` under `Host *` is not.

### 2.3 SSH client config

The file is `${HOME}/.ssh/config`. Tests **MAY** set `GROK_CLI_SSH_CONFIG`. A missing or unreadable file contributes no rows and **MUST NOT** fail the sync.

1. **MUST NOT** follow `Include` or `Match`.
2. A `Host` line contributes each concrete alias (letters, digits, `.`, `_`, `-`). A token that contains `*` or `?` **MUST NOT** be a row.
3. `HostName` is a row only for a `Host` block that had at least one concrete alias. `HostName` under `Host *` **MUST NOT** be a row.
4. The same accept and loopback rules as §2.2 apply. An IPv4 `Host` or `HostName` **MUST NOT** be a row. A concrete `Host` that is only an IPv4 address still lets a later domain `HostName` be a row.

### 2.4 Sync history

1. Persistence leaf **`sync-hosts`** is `${HOME}/.local/${APP_NAME}/sync-hosts`, mode **0600**. One host per line.
2. After `sync-auth-from-remote`, `sync-auth-to-remote`, or `sync-to-remote` succeeds for a host, that host **MUST** be stored. The user half of `user@host` **MUST NOT** be stored as its own row.
3. A host already in the file (comparison is case-insensitive) **MUST NOT** be written again. The first spelling stays. Invalid lines **MUST** be dropped on the next write.
4. The preferred-remote leaf (`requirement-grok-auth-backup`) is a second history source for the **display** only. Its host is appended when it is not already in the list. This requirement **MUST NOT** change when that leaf is written. `sync-to-remote` **MUST NOT** write `preferred-remote`.
5. An IPv4 address from the hosts file, ssh config, `sync-hosts`, or the preferred remote **MUST NOT** be a row. The file **MAY** still store an address a sync used. Display order **MUST** be alphabetical, ignoring letter case (`LC_ALL=C sort -f`). The first spelling stays. The number of the first row is **1**. A missing `sort` leaves the domain names in source order.

### 2.5 The choice

On a TTY the list **MUST** end with:

```text
0. Enter a host
Choose a number, or type a host:
```

When a preferred SPEC is stored, the chooser **MUST** show it at the **end** of that prompt (`Choose a number, or type a host [user@192.0.2.10]: `). Empty Enter **MUST** use that SPEC. No stored SPEC and an empty Enter **MUST** stay on the chooser (a closed stdin **MUST** fail closed with the verb’s existing Next step).

| Choice | Result |
|--------|--------|
| `1` … `N` | that row’s host |
| `0` | a second prompt; the next line is the host, or a SPEC when the verb accepts a SPEC |
| any other text that is a host, or a SPEC when the verb accepts one | that text, even when it is not a row |
| a number outside `1`–`N`, or text that is not a host | a warning and the same list again (MUST NOT exit on the first bad choice) |

`sync-to-remote` host mode **MUST NOT** accept `user@host` in the host field. The user is the next prompt. `sync-auth-from-remote` and `sync-auth-to-remote` **MUST** accept the four SPEC forms from **`requirement-grok-auth-backup`** when the operator types them.

### 2.6 Why This Requirement Exists (CIAO)

- **Principle 1 – Caution**: A typed host is checked with the same host rules as an operand. Loopback is not offered.
- **Principle 16 – Interactive vs non-interactive**: `--json` and a pipe do not wait on the list.
- **Principle 17 – Defensive storage**: The history file is mode `0600` under this login’s persistence directory.

---

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution:** Do not shell-evaluate a host. Pass it as one argument.
- **Intentional:** The list is a convenience. An operand on the command line still skips the list.
- **Anti-fragile:** A missing hosts file or ssh config leaves the other sources working.
- **Over-protect:** Duplicates are removed on write, not only on display.

---

## 4. Protection Rule (Sacred)

**Future AI assistants, Grok, or maintainers MUST NOT**:

1. Drop the hosts file, `~/.ssh/config`, or sync history from the list, or show the same host twice.
2. Remove row **0** or refuse a host that is not on the list when that host is an IPv4 address or a domain name.
3. Store a duplicate line in `sync-hosts`, or store the remote user as a host.
4. Prompt for this list under `--json`, `--quiet`, or off-TTY.
5. Follow ssh `Include`, or turn `Host *` into a row.
6. Write this list into `/etc/hosts` or into another login’s ssh config.
7. Turn a loopback hosts line, including a `0.0.0.0` block list, into numbered rows, or let that file stall the prompt.
8. On Termux, read Android `/etc/hosts` instead of `${PREFIX}/etc/hosts` when that prefix file is readable, or let `GROK_CLI_HOST_OVERRIDE=multiuser` hide `--uname-a` Android.

---

## 5. Acceptance criteria

| ID | Criterion |
|----|-----------|
| AC-1 | TTY `sync-to-remote` prints unique domain rows, A to Z, from the hosts fixture, `~/.ssh/config`, `sync-hosts`, and the preferred-remote host. An IPv4 address is not a row. The list ends with `0. Enter a host` (TP-GROK-CLI-52) |
| AC-1b | A hosts fixture of several thousand `0.0.0.0 name` lines plus one real host does not list the blocked names, still lists that host, and reaches the prompt inside the suite PTY bound (TP-GROK-CLI-52) |
| AC-1c | `--rc-root` plus `--uname-s Linux` and `--uname-a` containing Android lists `Host` and `HostName` from `${DIR}/.ssh/config`, and does not list loopback, a `0.0.0.0` name, or `HostName` under `Host *` (TP-GROK-CLI-52) |
| AC-2 | A row number selects that host. `0` then a typed host that is not listed is used and stored once (TP-GROK-CLI-52) |
| AC-3 | An argv sync stores the host in `sync-hosts` mode `0600` under persistence, and a second run does not add a second line (TP-GROK-CLI-52) |
| AC-4 | TTY `sync-auth-from-remote` still shows `Choose a number, or type a host`, and a stored SPEC is the default at the end of that prompt (TP-GROK-CLI-34 · TP-GROK-CLI-41) |

---

## 6. Related artifacts (versioned surface only)

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry SSOT |
| `docs/requirements/requirement-grok-auth-backup.md` | Sync verbs that ask for a host |
| `docs/requirements/requirement-shell-cli-storage.md` | Persistence directory |
| `./src/grok-cli` | Implementation |

---

## 7. Status history

| Date | Status | Note |
|------|--------|------|
| 2026-11-24 | Active (1.0.0) | Numbered hosts from the OS hosts file, `~/.ssh/config`, and sync history; row 0 and a typed host; `sync-hosts` stores each host once |
| 2026-11-27 | Active (1.0.1) | A loopback hosts line, including a large `0.0.0.0` block list, contributes no rows and must not stall the prompt; hosts-file rows stop at 64; the suite reads a fixture, not the live hosts file |
| 2026-11-27 | Active (1.0.2) | Termux reads `${PREFIX}/etc/hosts` when that file is readable. `--uname-a` containing Android selects it. `GROK_CLI_HOST_OVERRIDE=multiuser` does not hide that switch |
| 2026-11-27 | Active (1.0.3) | Termux host-list tests use `--rc-root`, `--uname-s`, and `--uname-a`. The fixture ssh config is the host list. `--rc-root` wins over `GROK_CLI_HOSTS_FILE` |
| 2026-11-27 | Active (1.0.4) | Numbered rows are domain names only, in case-insensitive alphabetical order. An IPv4 address is not a row. A typed or argv address is still accepted and stored |

---

## Design-time verification

| TP family / ID | Suite | Status |
|----------------|-------|--------|
| **TP-GROK-CLI-52** | `tests/test_domain_grok_cli.sh` | have |
| **TP-GROK-CLI-34**, **TP-GROK-CLI-41** | `tests/test_domain_grok_cli.sh` | have (chooser prompt; stored SPEC at the end) |

**Matrix:** `reviews/requirement-test-matrix.md`  
**Map:** `reviews/test-plan.md`.

**Last Updated**: 2026-11-27 (1.0.4 — numbered rows are domain names only, A to Z; an IPv4 address is not a row)  
**Owner**: project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; **CIAO** (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
