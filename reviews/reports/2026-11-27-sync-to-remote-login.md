# Review: sync-to-remote login prompt — grok-cli 1.8.54

**Date:** 2026-11-27
**Ship unit:** `src/grok-cli` **1.8.54**
**Law:** `requirement-grok-auth-backup` **1.13.0** · `requirement-hosts-number-lists` **1.0.3** · `requirement-shell-cli-default-interaction` **2.28.1** · `requirement-shell-cli-interface` **2.16.4** · `requirement-domain-grok-cli` **1.12.1**

## Scope

Menu **17** and a TTY `sync-to-remote` with no operands open the numbered host list, then ask for the login name. They do not ask how many computers. Command operands stay `N HOST USER`.

README section **Which computer a sync asks for** and `images/grok-sync-hosts.png`. The figure’s terminal panel is a capture of `grok-cli sync-to-remote` against a hosts file that also held 4,000 `0.0.0.0` lines. Those lines are not rows. The printed list is the real computers only. Choosing row 1 prints `Remote user:`. The hosts-file card says Termux reads `${PREFIX}/etc/hosts` when that file is readable.

The hard-assign comment and `VERSION=` are both **1.8.54**. `src/grok-cli.sha256` is the bare hex of that ship unit.

## Verdict

**Pass.** Full `sh tests/run.sh` at 1.8.54 is PASS=1251 FAIL=0 SKIP=0. The capture reached `Choose a number, or type a host` in about 0.2s with those 4,000 block-list lines present. Product version is 1.8.54 so the README badge matches `VERSION=`.
