#!/bin/bash

authenticate() {
    local acc_num="$1"
    local pin="$2"
    local hashed_pin=$(hash_string "$pin")

    if ! account_exists "$acc_num"; then
        print_error "Account does not exist!"
        return 1
    fi

    local stored_pin=$(get_field_from_account "$acc_num" "pin")
    local status=$(get_field_from_account "$acc_num" "status")
    local attempts=$(get_field_from_account "$acc_num" "failed_attempts")

    if [[ "$status" == "LOCKED" ]]; then
        print_error "Account is locked. Please visit nearest branch."
        return 1
    fi

    if [[ "$stored_pin" == "$hashed_pin" ]]; then
        update_account_field "$acc_num" "failed_attempts" "0"
        update_account_field "$acc_num" "status" "ACTIVE"
        return 0
    else
        local new_attempts=$((attempts + 1))
        update_account_field "$acc_num" "failed_attempts" "$new_attempts"

        if [[ $new_attempts -ge $MAX_PIN_ATTEMPTS ]]; then
            update_account_field "$acc_num" "status" "LOCKED"
            print_error "Account locked due to $MAX_PIN_ATTEMPTS failed attempts."
        else
            local remaining=$((MAX_PIN_ATTEMPTS - new_attempts))
            print_error "Invalid PIN. $remaining attempt(s) remaining."
        fi
        return 1
    fi
}

verify_pin() {
    local acc_num="$1"
    local pin="$2"
    local hashed_pin=$(hash_string "$pin")
    local stored_pin=$(get_field_from_account "$acc_num" "pin")

    if [[ "$stored_pin" == "$hashed_pin" ]]; then
        return 0
    else
        return 1
    fi
}

change_pin() {
    local acc_num="$1"
    local current_pin="$2"
    local new_pin="$3"
    local confirm_pin="$4"

    if ! verify_pin "$acc_num" "$current_pin"; then
        print_error "Current PIN is incorrect."
        return 1
    fi

    if ! validate_pin "$new_pin"; then
        print_error "New PIN must be exactly 4 digits."
        return 1
    fi

    if [[ "$new_pin" != "$confirm_pin" ]]; then
        print_error "New PIN and confirm PIN do not match."
        return 1
    fi

    if [[ "$current_pin" == "$new_pin" ]]; then
        print_error "New PIN cannot be same as current PIN."
        return 1
    fi

    local hashed_new=$(hash_string "$new_pin")
    update_account_field "$acc_num" "pin" "$hashed_new"
    print_success "PIN changed successfully."
    return 0
}

reset_failed_attempts() {
    local acc_num="$1"
    update_account_field "$acc_num" "failed_attempts" "0"
}
