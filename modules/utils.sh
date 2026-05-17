#!/bin/bash

source "$(dirname "$0")/config/system.cnf"

clear_screen() {
    clear
}

print_header() {
    local title="$1"
    local width=60
    local padding=$(( (width - ${#title} - 2) / 2 ))
    printf "%${width}s\n" "" | tr ' ' '='
    printf "%${padding}s %s %${padding}s\n" "" "$title" "" | sed 's/ $//'
    printf "%${width}s\n" "" | tr ' ' '='
}

print_box() {
    local text="$1"
    local width=60
    local len=${#text}
    local padding=$(( (width - len - 2) / 2 ))
    printf "%${width}s\n" "" | tr ' ' '─'
    printf "│%${padding}s%s%${padding}s│\n" "" "$text" "" | sed 's/ $//'
    printf "%${width}s\n" "" | tr ' ' '─'
}

print_success() {
    local msg="$1"
    echo -e "\033[32m✓ $msg\033[0m"
}

print_error() {
    local msg="$1"
    echo -e "\033[31m✗ $msg\033[0m"
}

print_warning() {
    local msg="$1"
    echo -e "\033[33m⚠ $msg\033[0m"
}

print_info() {
    local msg="$1"
    echo -e "\033[36mℹ $msg\033[0m"
}

pause() {
    echo ""
    read -p "Press Enter to continue..." key
}

get_input() {
    local prompt="$1"
    local var_name="$2"
    read -p "$prompt: " "$var_name"
}

get_secret() {
    local prompt="$1"
    local var_name="$2"
    read -s -p "$prompt: " "$var_name"
    echo ""
}

validate_number() {
    local num="$1"
    if [[ "$num" =~ ^[0-9]+(\.[0-9]{1,2})?$ ]]; then
        return 0
    else
        return 1
    fi
}

validate_pin() {
    local pin="$1"
    if [[ "$pin" =~ ^[0-9]{4}$ ]]; then
        return 0
    else
        return 1
    fi
}

validate_account_number() {
    local acc="$1"
    if [[ "$acc" =~ ^[0-9]{10}$ ]]; then
        return 0
    else
        return 1
    fi
}

format_currency() {
    local amount="$1"
    printf "₹%.2f" "$amount"
}

generate_account_number() {
    date +%s%N | cut -b1-10
}

hash_string() {
    local str="$1"
    echo -n "$str" | sha256sum | cut -d' ' -f1
}

get_current_date() {
    date "+%Y-%m-%d %H:%M:%S"
}

get_date_only() {
    date "+%Y-%m-%d"
}

get_time_only() {
    date "+%H:%M:%S"
}

trim() {
    local var="$1"
    echo -n "$var" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

to_upper() {
    local str="$1"
    echo "$str" | tr '[:lower:]' '[:upper:]'
}

to_lower() {
    local str="$1"
    echo "$str" | tr '[:upper:]' '[:lower:]'
}

account_exists() {
    local acc_num="$1"
    local acc_file="$ACCOUNTS_DIR/${acc_num}.dat"
    if [[ -f "$acc_file" ]]; then
        return 0
    else
        return 1
    fi
}

get_account_data() {
    local acc_num="$1"
    local acc_file="$ACCOUNTS_DIR/${acc_num}.dat"
    if [[ -f "$acc_file" ]]; then
        cat "$acc_file"
    fi
}

get_field_from_account() {
    local acc_num="$1"
    local field="$2"
    local acc_file="$ACCOUNTS_DIR/${acc_num}.dat"
    if [[ -f "$acc_file" ]]; then
        grep "^$field:" "$acc_file" | cut -d':' -f2
    fi
}

update_account_field() {
    local acc_num="$1"
    local field="$2"
    local value="$3"
    local acc_file="$ACCOUNTS_DIR/${acc_num}.dat"
    if [[ -f "$acc_file" ]]; then
        sed -i "s/^$field:.*/$field:$value/" "$acc_file"
        return 0
    fi
    return 1
}

log_transaction() {
    local acc_num="$1"
    local txn_type="$2"
    local amount="$3"
    local description="$4"
    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    local date_time=$(get_current_date)
    echo "$date_time|$txn_type|$amount|$description" >> "$txn_file"
}

get_transaction_history() {
    local acc_num="$1"
    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    if [[ -f "$txn_file" ]]; then
        cat "$txn_file"
    fi
}

print_receipt() {
    local title="$1"
    shift
    local width=50
    echo ""
    printf "%${width}s\n" "" | tr ' ' '═'
    printf "  %s\n" "$title"
    printf "%${width}s\n" "" | tr ' ' '═'
    while [[ $# -gt 0 ]]; do
        printf "  %-20s : %s\n" "$1" "$2"
        shift 2
    done
    printf "%${width}s\n" "" | tr ' ' '═'
    echo ""
}
