#!/bin/bash

create_account() {
    clear
    print_header "CREATE NEW ACCOUNT"
    echo ""

    local name=""
    local phone=""
    local email=""
    local account_type=""
    local initial_balance=""

    get_input "Full Name" name
    while [[ -z "$name" ]]; do
        print_error "Name cannot be empty!"
        get_input "Full Name" name
    done

    get_input "Phone Number (10 digits)" phone
    while [[ ! "$phone" =~ ^[0-9]{10}$ ]]; do
        print_error "Please enter valid 10 digit phone number!"
        get_input "Phone Number (10 digits)" phone
    done

    get_input "Email Address" email
    while [[ ! "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; do
        print_error "Please enter valid email address!"
        get_input "Email Address" email
    done

    echo ""
    echo "Account Type:"
    echo "  1. Savings"
    echo "  2. Current"
    local type_choice=""
    get_input "Select (1/2)" type_choice
    case "$type_choice" in
        1) account_type="SAVINGS" ;;
        2) account_type="CURRENT" ;;
        *) account_type="SAVINGS" ;;
    esac

    echo ""
    get_input "Initial Balance (min ₹1000)" initial_balance
    while ! validate_number "$initial_balance" || (( $(echo "$initial_balance < 1000" | bc -l) )); do
        print_error "Minimum balance should be ₹1000"
        get_input "Initial Balance (min ₹1000)" initial_balance
    done

    local acc_num=$(generate_account_number)
    local pin=""
    local confirm_pin=""

    echo ""
    echo "Set Your 4-Digit PIN:"
    while true; do
        get_input "Enter 4-Digit PIN" pin
        if ! validate_pin "$pin"; then
            print_error "PIN must be exactly 4 digits!"
            continue
        fi
        get_input "Confirm PIN" confirm_pin
        if [[ "$pin" != "$confirm_pin" ]]; then
            print_error "PINs do not match! Try again."
            continue
        fi
        break
    done

    local hashed_pin=$(hash_string "$pin")
    local date_created=$(get_current_date)
    local acc_file="$ACCOUNTS_DIR/${acc_num}.dat"

    cat > "$acc_file" << EOF
account_number:$acc_num
name:$name
phone:$phone
email:$email
account_type:$account_type
balance:$initial_balance
pin:$hashed_pin
status:ACTIVE
failed_attempts:0
date_created:$date_created
EOF

    touch "$TRANSACTIONS_DIR/${acc_num}.log"

    echo ""
    print_success "Account Created Successfully!"
    echo ""
    print_box "IMPORTANT - Please Note Your Details"
    echo ""
    printf "  %-20s : %s\n" "Account Number" "$acc_num"
    printf "  %-20s : %s\n" "Name" "$name"
    printf "  %-20s : %s\n" "Account Type" "$account_type"
    printf "  %-20s : %s\n" "Initial Balance" "$(format_currency "$initial_balance")"
    echo ""
    print_warning "Your Account Number is: $acc_num"
    print_warning "Please remember your Account Number and PIN!"
    echo ""
    pause
}

view_account_details() {
    local acc_num="$1"
    clear
    print_header "ACCOUNT DETAILS"
    echo ""

    if ! account_exists "$acc_num"; then
        print_error "Account not found!"
        pause
        return 1
    fi

    local name=$(get_field_from_account "$acc_num" "name")
    local phone=$(get_field_from_account "$acc_num" "phone")
    local email=$(get_field_from_account "$acc_num" "email")
    local account_type=$(get_field_from_account "$acc_num" "account_type")
    local balance=$(get_field_from_account "$acc_num" "balance")
    local status=$(get_field_from_account "$acc_num" "status")
    local date_created=$(get_field_from_account "$acc_num" "date_created")

    printf "  %-20s : %s\n" "Account Number" "$acc_num"
    printf "  %-20s : %s\n" "Name" "$name"
    printf "  %-20s : %s\n" "Phone" "$phone"
    printf "  %-20s : %s\n" "Email" "$email"
    printf "  %-20s : %s\n" "Account Type" "$account_type"
    printf "  %-20s : %s\n" "Balance" "$(format_currency "$balance")"
    printf "  %-20s : %s\n" "Status" "$status"
    printf "  %-20s : %s\n" "Date Created" "$date_created"
    echo ""
    pause
}

update_account() {
    local acc_num="$1"
    local field="$2"
    local value="$3"

    if update_account_field "$acc_num" "$field" "$value"; then
        return 0
    else
        return 1
    fi
}

close_account() {
    local acc_num="$1"

    echo ""
    print_warning "This will permanently close your account!"
    local confirm=""
    get_input "Type 'YES' to confirm" confirm

    if [[ "$(to_upper "$confirm")" != "YES" ]]; then
        print_info "Account closure cancelled."
        return 1
    fi

    local balance=$(get_field_from_account "$acc_num" "balance")
    if (( $(echo "$balance > 0" | bc -l) )); then
        print_error "Please withdraw all balance before closing account."
        return 1
    fi

    rm "$ACCOUNTS_DIR/${acc_num}.dat"
    rm "$TRANSACTIONS_DIR/${acc_num}.log"
    print_success "Account closed successfully."
    return 0
}
