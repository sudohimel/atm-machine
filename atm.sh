#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config/system.cnf"
source "$SCRIPT_DIR/modules/utils.sh"
source "$SCRIPT_DIR/modules/auth.sh"
source "$SCRIPT_DIR/modules/account.sh"
source "$SCRIPT_DIR/modules/transaction.sh"
source "$SCRIPT_DIR/modules/transfer.sh"
source "$SCRIPT_DIR/modules/notification.sh"

CURRENT_USER=""
SESSION_START=""

show_main_menu() {
    clear
    print_header "WELCOME TO $SYSTEM_NAME"
    echo ""
    echo "  Version: $SYSTEM_VERSION"
    echo ""
    echo "  1. Create New Account"
    echo "  2. Login to Account"
    echo "  3. Exit"
    echo ""
}

show_operations_menu() {
    clear
    print_header "ATM OPERATIONS"
    echo ""
    echo "  Logged in as: $CURRENT_USER"
    echo ""
    echo "  1. Cash Withdrawal"
    echo "  2. Cash Deposit"
    echo "  3. Balance Inquiry"
    echo "  4. Fund Transfer"
    echo "  5. Request Money"
    echo "  6. Pay Money Requests"
    echo "  7. Mini Statement"
    echo "  8. Full Statement"
    echo "  9. Account Details"
    echo "  10. Change PIN"
    echo "  11. Notifications"
    echo "  12. Logout"
    echo ""
}

handle_main_choice() {
    local choice="$1"
    case "$choice" in
        1)
            create_account
            ;;
        2)
            login_flow
            ;;
        3)
            clear
            echo ""
            print_info "Thank you for using $SYSTEM_NAME"
            echo ""
            exit 0
            ;;
        *)
            print_error "Invalid option! Please try again."
            pause
            ;;
    esac
}

handle_operation_choice() {
    local choice="$1"
    case "$choice" in
        1)
            withdraw "$CURRENT_USER"
            ;;
        2)
            deposit "$CURRENT_USER"
            ;;
        3)
            check_balance "$CURRENT_USER"
            ;;
        4)
            transfer_funds "$CURRENT_USER"
            ;;
        5)
            request_money "$CURRENT_USER"
            ;;
        6)
            pay_requested_money "$CURRENT_USER"
            ;;
        7)
            view_mini_statement "$CURRENT_USER"
            ;;
        8)
            get_full_statement "$CURRENT_USER"
            ;;
        9)
            view_account_details "$CURRENT_USER"
            ;;
        10)
            change_pin_flow
            ;;
        11)
            show_notifications
            ;;
        12)
            logout
            ;;
        *)
            print_error "Invalid option! Please try again."
            pause
            ;;
    esac
}

login_flow() {
    clear
    print_header "ACCOUNT LOGIN"
    echo ""

    local acc_num=""
    local pin=""

    get_input "Enter Account Number" acc_num
    if ! validate_account_number "$acc_num"; then
        print_error "Invalid account number format!"
        pause
        return
    fi

    if ! account_exists "$acc_num"; then
        print_error "Account does not exist!"
        pause
        return
    fi

    get_secret "Enter PIN" pin

    if authenticate "$acc_num" "$pin"; then
        CURRENT_USER="$acc_num"
        SESSION_START=$(date +%s)
        show_security_notification "$CURRENT_USER" "Successful login to your account."
        print_success "Login successful!"
        pause
    else
        print_error "Login failed!"
        pause
    fi
}

change_pin_flow() {
    clear
    print_header "CHANGE PIN"
    echo ""

    local current_pin=""
    local new_pin=""
    local confirm_pin=""

    get_secret "Enter Current PIN" current_pin
    echo ""
    get_input "Enter New PIN" new_pin
    get_input "Confirm New PIN" confirm_pin

    if change_pin "$CURRENT_USER" "$current_pin" "$new_pin" "$confirm_pin"; then
        show_security_notification "$CURRENT_USER" "PIN changed successfully."
        pause
    else
        pause
    fi
}

show_notifications() {
    clear
    print_header "NOTIFICATIONS"
    echo ""

    local notifications=$(get_notifications "$CURRENT_USER")

    if [[ -z "$notifications" ]]; then
        print_info "No notifications."
    else
        echo "$notifications"
    fi

    echo ""
    local clear_choice=""
    get_input "Clear all notifications? (YES/NO)" clear_choice
    if [[ "$(to_upper "$clear_choice")" == "YES" ]]; then
        clear_notifications "$CURRENT_USER"
        print_success "Notifications cleared."
    fi

    pause
}

logout() {
    show_security_notification "$CURRENT_USER" "Logged out from your account."
    CURRENT_USER=""
    SESSION_START=""
    print_success "Logged out successfully!"
    pause
}

main() {
    while true; do
        show_main_menu
        local main_choice=""
        get_input "Select Option" main_choice
        handle_main_choice "$main_choice"
    done
}

operations_loop() {
    while true; do
        show_operations_menu
        local ops_choice=""
        get_input "Select Option" ops_choice
        handle_operation_choice "$ops_choice"

        if [[ "$ops_choice" == "12" ]]; then
            break
        fi
    done
}

main
