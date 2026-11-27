#!/bin/sh
# =============================================================================
# tests/run.sh — CI entrypoint for grok-cli
# =============================================================================
#
# GENERAL PURPOSE:
# Run the product test suite offline-friendly, isolated HOME, no public network.
#
# Usage:
#   ./tests/run.sh
#   sh tests/run.sh
#   sh tests/run.sh sync
# Domain groups: sudoers, crontab, sync, session, run, probe
#
# Exit 0 when all assertions pass; non-zero when any fail.
# =============================================================================

set -u

TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)
export TESTS_ROOT REPO_ROOT
SCRIPT="${REPO_ROOT}/src/grok-cli"
export SCRIPT
APP_NAME="grok-cli"
export APP_NAME

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"
# shellcheck source=test_cli.sh
. "${TESTS_ROOT}/test_cli.sh"
# shellcheck source=test_local_lifecycle.sh
. "${TESTS_ROOT}/test_local_lifecycle.sh"
# shellcheck source=test_domain_grok_cli.sh
. "${TESTS_ROOT}/test_domain_grok_cli.sh"
# shellcheck source=test_grok_setup.sh
. "${TESTS_ROOT}/test_grok_setup.sh"
# shellcheck source=test_online_install.sh
. "${TESTS_ROOT}/test_online_install.sh"

PASS=0
FAIL=0
SKIP=0

_cleanup() {
    ci_cleanup_env 2>/dev/null || true
}
trap _cleanup EXIT INT HUP TERM

printf 'grok-cli CI tests\n'
printf 'script: %s\n' "${SCRIPT}"

if [ ! -f "${SCRIPT}" ]; then
    printf 'ERROR: ship unit missing: %s\n' "${SCRIPT}" >&2
    exit 2
fi
if [ ! -x "${SCRIPT}" ]; then
    chmod +x "${SCRIPT}" 2>/dev/null || true
fi

case "${1:-all}" in
    all)
        run_test_cli
        run_test_local_lifecycle
        run_test_domain_grok_cli
        run_test_grok_setup
        run_test_online_install
        ;;
    sudoers) run_test_domain_sudoers ;;
    crontab) run_test_domain_crontab ;;
    sync) run_test_domain_sync ;;
    session) run_test_domain_session ;;
    run) run_test_domain_run ;;
    probe) run_test_domain_probe ;;
    *)
        printf 'Unknown test group: %s\n' "${1}" >&2
        printf 'Use: all, sudoers, crontab, sync, session, run, probe\n' >&2
        exit 2
        ;;
esac

printf '\n== summary ==\n'
printf 'PASS=%s FAIL=%s SKIP=%s\n' "${PASS}" "${FAIL}" "${SKIP}"

if [ "${FAIL}" -gt 0 ]; then
    printf 'RESULT: FAILED\n' >&2
    exit 1
fi

printf 'RESULT: OK\n'
exit 0
