# Review: hosts number list — grok-cli 1.8.52

**Date:** 2026-11-27  
**Ship unit:** `src/grok-cli` **1.8.52**  
**Law:** `requirement-hosts-number-lists` **1.0.1**

## Scope

README section **Which computer a sync asks for** and `images/grok-sync-hosts.png`.

On a terminal, `sync-auth-from-remote`, `sync-auth-to-remote`, and `sync-to-remote` show one numbered list. The hosts file is first. A line whose address is loopback, or is not an IPv4 address, adds no rows. A `0.0.0.0` block list is not the list and does not stall the question. A real IPv4 line lists that address and each later name. That part stops at 64 rows. Then `~/.ssh/config` (`Host` and `HostName`; no `Include`; no pattern with `*` or `?`). Then `~/.local/grok-cli/sync-hosts` and a preferred host that is not already listed. Row **0** and a typed host still work. `sync-to-remote` does not write `preferred-remote`. Linux, Termux, and macOS read `/etc/hosts`.

The figure’s terminal panel is a capture of `grok-cli sync-to-remote` against a hosts file that also held 4,000 `0.0.0.0` lines. Those lines are not rows. The printed list is the real computers only.

## Verdict

**Pass.** Full `sh tests/run.sh` at 1.8.52 is PASS=1243 FAIL=0 SKIP=0. Product version is 1.8.52 so the README badge matches `VERSION=`. The Core suite sets `GROK_CLI_HOSTS_FILE` and does not read the computer’s live hosts file.
