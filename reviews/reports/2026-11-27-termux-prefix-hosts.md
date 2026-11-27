# Review: Termux prefix hosts file — grok-cli 1.8.53

**Date:** 2026-11-27
**Ship unit:** `src/grok-cli` **1.8.54** (this change was prepared as 1.8.53 and ships in 1.8.54)
**Law:** `requirement-hosts-number-lists` **1.0.3**

## Scope

On Termux, Android `/etc/hosts` is loopback or a `0.0.0.0` block list. The numbered host list was empty because the program read that file and did not read `${PREFIX}/etc/hosts`.

The Core suite exported `GROK_CLI_HOSTS_FILE` and `GROK_CLI_HOST_OVERRIDE=multiuser` for every case, so `--uname-a` with `Android` never selected the prefix file. **TP-GROK-CLI-52** now unsets `GROK_CLI_HOSTS_FILE`, keeps the multiuser override, passes `--uname-a` with `Android`, and points `PREFIX` at a fixture whose `etc/hosts` holds `198.51.100.20 termux-box.example`.

## Verdict

**Pass** for this change. The five new Termux assertions in **TP-GROK-CLI-52** passed. `sh tests/run.sh sync` is PASS=153 FAIL=7 SKIP=0. The seven failures are the pre-existing **TP-GROK-CLI-42** `_store` miss when the sudoers group does not run first. The full suite at **1.8.54**, which includes this change, is PASS=1251 FAIL=0 SKIP=0.
