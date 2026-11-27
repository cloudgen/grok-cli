# Review: domain-only host list — grok-cli 1.8.55

**Date:** 2026-11-27
**Ship unit:** `src/grok-cli` **1.8.55**
**Law:** `requirement-hosts-number-lists` **1.0.4**

## Scope

On a terminal, `sync-auth-from-remote`, `sync-auth-to-remote`, and `sync-to-remote` show domain names only, in case-insensitive alphabetical order. An IPv4 address from the hosts file, `~/.ssh/config`, `sync-hosts`, or the preferred remote is not a row. A single label such as `box` stays a row. Typing a host, or passing one on the command line, still accepts an address, and a successful sync still stores it.

README section **Which computer a sync asks for** and `images/grok-sync-hosts.png`. The figure’s terminal panel is a capture of `grok-cli sync-to-remote` against a hosts file that also held 4,000 `0.0.0.0` lines. Those lines are not rows. The printed list is `box`, `box.example.com`, `desk`, `desk.example.com`, `from-history.example`, `kept.example`. `192.0.2.10` is not a row. Choosing 1 prints `Remote user:`. The prompt arrived in about 0.4s.

The hard-assign comment and `VERSION=` are both **1.8.55**. `src/grok-cli.sha256` is the bare hex of that ship unit.

## Verdict

**Pass.** Full `sh tests/run.sh` at 1.8.55 is PASS=1252 FAIL=0 SKIP=0. **TP-GROK-CLI-52** checks the alphabetical domain list, the omitted address, the block-list pick of `box`, and an argv address still stored in `sync-hosts`.
