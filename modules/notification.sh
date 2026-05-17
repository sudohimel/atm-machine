#!/bin/bash

send_notification() {
    local acc_num="$1"
    local message="$2"
    local notification_type="${3:-INFO}"

    local notif_file="$PENDING_DIR/${acc_num}_notifications.log"
    local date_time=$(get_current_date)
    echo "[$date_time] [$notification_type] $message" >> "$notif_file"
}

get_notifications() {
    local acc_num="$1"
    local notif_file="$PENDING_DIR/${acc_num}_notifications.log"

    if [[ -f "$notif_file" ]]; then
        cat "$notif_file"
    fi
}

clear_notifications() {
    local acc_num="$1"
    local notif_file="$PENDING_DIR/${acc_num}_notifications.log"

    if [[ -f "$notif_file" ]]; then
        rm "$notif_file"
    fi
}

show_transaction_notification() {
    local acc_num="$1"
    local txn_type="$2"
    local amount="$3"

    local message=""
    case "$txn_type" in
        "DEPOSIT")
            message="₹$amount has been credited to your account."
            ;;
        "WITHDRAWAL")
            message="₹$amount has been debited from your account."
            ;;
        "TRANSFER_IN")
            message="₹$amount has been transferred to your account."
            ;;
        "TRANSFER_OUT")
            message="₹$amount has been transferred from your account."
            ;;
        "PAYMENT")
            message="Payment of ₹$amount processed successfully."
            ;;
        "RECEIVED")
            message="You received ₹$amount."
            ;;
    esac

    send_notification "$acc_num" "$message" "TRANSACTION"
}

show_bill_payment_notification() {
    local acc_num="$1"
    local bill_type="$2"
    local amount="$3"

    local message="Bill payment of ₹$amount for $bill_type completed."
    send_notification "$acc_num" "$message" "BILL_PAYMENT"
}

show_security_notification() {
    local acc_num="$1"
    local message="$2"

    send_notification "$acc_num" "$message" "SECURITY"
}

show_account_notification() {
    local acc_num="$1"
    local message="$2"

    send_notification "$acc_num" "$message" "ACCOUNT"
}
