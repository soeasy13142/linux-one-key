#!/usr/bin/env bats
# mode.bats - Lite/Full 模式模块测试

setup() {
    export TEST_DIR="$(mktemp -d)"
    export SCRIPT_DIR="${BATS_TEST_DIRNAME}/../.."

    source "${SCRIPT_DIR}/scripts/base/mode.sh"

    # 默认取消模式设置
    unset INSTALL_MODE
}

teardown() {
    rm -rf "${TEST_DIR}"
    unset INSTALL_MODE
}

@test "mode: MODE_LITE_MODULES contains core modules" {
    [[ " ${MODE_LITE_MODULES[*]} " == *" ssh "* ]]
    [[ " ${MODE_LITE_MODULES[*]} " == *" firewall "* ]]
    [[ " ${MODE_LITE_MODULES[*]} " == *" kernel "* ]]
}

@test "mode: MODE_FULL_MODULES contains full-only modules" {
    [[ " ${MODE_FULL_MODULES[*]} " == *" fail2ban "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" audit "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" users "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" filesystem "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" services "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" k3s "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" swap "* ]]
    [[ " ${MODE_FULL_MODULES[*]} " == *" autoupdate "* ]]
}

@test "mode: MODE_ALL_MODULES contains all modules" {
    local count=0
    for m in "${MODE_ALL_MODULES[@]}"; do
        case "${m}" in
            ssh|firewall|kernel|fail2ban|audit|users|filesystem|services|k3s|swap|autoupdate) count=$((count + 1)) ;;
        esac
    done
    [[ "${count}" -eq 11 ]]
}

@test "mode: is_mode_full returns true by default" {
    unset INSTALL_MODE
    is_mode_full
}

@test "mode: is_mode_lite returns true when INSTALL_MODE=lite" {
    INSTALL_MODE="lite"
    is_mode_lite
}

@test "mode: is_mode_lite returns false when INSTALL_MODE=full" {
    INSTALL_MODE="full"
    ! is_mode_lite
}

@test "mode: is_module_lite returns true for ssh" {
    is_module_lite "ssh"
}

@test "mode: is_module_lite returns false for fail2ban" {
    ! is_module_lite "fail2ban"
}

@test "mode: is_module_available returns true for lite modules in full mode" {
    INSTALL_MODE="full"
    is_module_available "ssh"
}

@test "mode: is_module_available returns true for full modules in full mode" {
    INSTALL_MODE="full"
    is_module_available "fail2ban"
}

@test "mode: is_module_available returns false for full modules in lite mode" {
    INSTALL_MODE="lite"
    ! is_module_available "fail2ban"
}

@test "mode: is_module_available returns true for lite modules in lite mode" {
    INSTALL_MODE="lite"
    is_module_available "ssh"
}

_prepare_install_test_copy() {
    ln -snf "${SCRIPT_DIR}/scripts" "${TEST_DIR}/scripts"
    sed '/^main "\$@"$/d' "${SCRIPT_DIR}/install.sh" > "${TEST_DIR}/install-test.sh"
}

@test "install.sh: --lite parses args before load_dependencies (loads cleanup.sh, skips full-only modules)" {
    _prepare_install_test_copy
    run bash -c '
        source "'"${TEST_DIR}"'/install-test.sh"
        load_core_dependencies
        _parse_args --lite
        load_dependencies
        declare -F cleanup_lite_traces >/dev/null
        [[ -z "${_SWAP_LOADED:-}" ]]
        [[ -z "${_FAIL2BAN_LOADED:-}" ]]
        [[ -z "${_SUDO_LOADED:-}" ]]
        [[ -z "${_DOCKER_LOADED:-}" ]]
        [[ -z "${_BACKUP_CENTER_LOADED:-}" ]]
        [[ -z "${_DASHBOARD_LOADED:-}" ]]
    '
    [ "$status" -eq 0 ]
}

@test "install.sh: main() parses args before loading mode-gated dependencies" {
    local main_body
    main_body=$(sed -n '/^main()/,/^}/p' "${SCRIPT_DIR}/install.sh")
    local parse_line load_line
    parse_line=$(printf '%s\n' "${main_body}" | grep -nE '^[[:space:]]*_parse_args\b' | head -1 | cut -d: -f1)
    load_line=$(printf '%s\n' "${main_body}" | grep -nE '^[[:space:]]*load_dependencies$' | head -1 | cut -d: -f1)
    [[ -n "${parse_line}" ]]
    [[ -n "${load_line}" ]]
    [[ "${parse_line}" -lt "${load_line}" ]]
}

@test "install.sh: show_main_menu in lite mode hides full-only items and keeps lite items" {
    _prepare_install_test_copy
    run bash -c '
        export LANG_CODE="zh"
        source "'"${TEST_DIR}"'/install-test.sh"
        load_core_dependencies
        _parse_args --lite
        load_dependencies
        get_detected_os() { echo "debian"; }
        get_detected_os_version() { echo "12"; }
        get_detected_arch() { echo "arm64"; }
        get_ssh_port() { echo "22"; }
        show_main_menu
    '
    [ "$status" -eq 0 ]
    # Lite items present
    [[ "$output" == *"[1]"* ]]
    [[ "$output" == *"[2]"* ]]
    [[ "$output" == *"[3]"* ]]
    [[ "$output" == *"[7]"* ]]
    [[ "$output" == *"[11]"* ]]
    [[ "$output" == *"[12]"* ]]
    [[ "$output" == *"[19]"* ]]
    [[ "$output" == *"[0]"* ]]
    # Full-only items hidden
    [[ "$output" != *"[4]"* ]]
    [[ "$output" != *"[5]"* ]]
    [[ "$output" != *"[6]"* ]]
    [[ "$output" != *"[8]"* ]]
    [[ "$output" != *"[9]"* ]]
    [[ "$output" != *"[10]"* ]]
    [[ "$output" != *"[13]"* ]]
    [[ "$output" != *"[14]"* ]]
    [[ "$output" != *"[15]"* ]]
    [[ "$output" != *"[16]"* ]]
    [[ "$output" != *"[17]"* ]]
    [[ "$output" != *"[18]"* ]]
    [[ "$output" != *"[20]"* ]]
    [[ "$output" != *"[21]"* ]]
    [[ "$output" != *"[22]"* ]]
    [[ "$output" != *"Security Plus"* ]]
}

@test "install.sh: show_main_menu in full mode displays full-only items" {
    _prepare_install_test_copy
    run bash -c '
        export LANG_CODE="zh"
        source "'"${TEST_DIR}"'/install-test.sh"
        load_core_dependencies
        _parse_args
        load_dependencies
        get_detected_os() { echo "debian"; }
        get_detected_os_version() { echo "12"; }
        get_detected_arch() { echo "arm64"; }
        get_ssh_port() { echo "22"; }
        show_main_menu
    '
    [ "$status" -eq 0 ]
    [[ "$output" == *"[4]"* ]]
    [[ "$output" == *"[13]"* ]]
    [[ "$output" == *"[17]"* ]]
    [[ "$output" == *"[20]"* ]]
    [[ "$output" == *"[22]"* ]]
}
