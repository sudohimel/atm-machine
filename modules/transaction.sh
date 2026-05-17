#!/bin/bash

check_balance() {
    local acc_num="$1"
    local balance=$(get_field_from_account "$acc_num" "balance")
    clear
    print_header "BALANCE INQUIRY"
    echo ""
    printf "  %-20s : %s\n" "Account Number" "$acc_num"
    printf "  %-20s : %s\n" "Available Balance" "$(format_currency "$balance")"
    echo ""
    pause
}

deposit() {
    local acc_num="$1"
    clear
    print_header "CASH DEPOSIT"
    echo ""

    local amount=""
    get_input "Enter Amount to Deposit" amount

    if ! validate_number "$amount"; then
        print_error "Invalid amount format!"
        pause
        return 1
    fi

    if (( $(echo "$amount <= 0" | bc -l) )); then
        print_error "Amount must be greater than zero!"
        pause
        return 1
    fi

    if (( $(echo "$amount > 500000" | bc -l) )); then
        print_error "Maximum single deposit limit is ₹500,000"
        pause
        return 1
    fi

    local current_balance=$(get_field_from_account "$acc_num" "balance")
    local new_balance=$(echo "$current_balance + $amount" | bc -l)
    update_account_field "$acc_num" "balance" "$new_balance"
    log_transaction "$acc_num" "DEPOSIT" "$amount" "Cash Deposit"

    print_receipt "DEPOSIT RECEIPT" \
        "Account Number" "$acc_num" \
        "Amount Deposited" "$(format_currency "$amount")" \
        "New Balance" "$(format_currency "$new_balance")" \
        "Date & Time" "$(get_current_date)"

    pause
}

withdraw() {
    local acc_num="$1"
    clear
    print_header "CASH WITHDRAWAL"
    echo ""

    local amount=""
    get_input "Enter Amount to Withdraw" amount

    if ! validate_number "$amount"; then
        print_error "Invalid amount format!"
        pause
        return 1
    fi

    if (( $(echo "$amount <= 0" | bc -l) )); then
        print_error "Amount must be greater than zero!"
        pause
        return 1
    fi

    if (( $(echo "$amount > $MAX_WITHDRAWAL" | bc -l) )); then
        print_error "Maximum withdrawal limit is $(format_currency "$MAX_WITHDRAWAL")"
        pause
        return 1
    fi

    local current_balance=$(get_field_from_account "$acc_num" "balance")

    if (( $(echo "$amount > $current_balance" | bc -l) )); then
        print_error "Insufficient balance!"
        print_info "Available Balance: $(format_currency "$current_balance")"
        pause
        return 1
    fi

    local new_balance=$(echo "$current_balance - $amount" | bc -l)
    update_account_field "$acc_num" "balance" "$new_balance"
    log_transaction "$acc_num" "WITHDRAWAL" "$amount" "Cash Withdrawal"

    print_receipt "WITHDRAWAL RECEIPT" \
        "Account Number" "$acc_num" \
        "Amount Withdrawn" "$(format_currency "$amount")" \
        "Remaining Balance" "$(format_currency "$new_balance")" \
        "Date & Time" "$(get_current_date)"

    pause
}

view_mini_statement() {
    local acc_num="$1"
    clear
    print_header "MINI STATEMENT"
    echo ""

    printf "  %-20s : %s\n" "Account Number" "$acc_num"
    printf "  %-20s : %s\n" "Available Balance" "$(format_currency "$(get_field_from_account "$acc_num" "balance")")"
    echo ""
    printf "  %-10s %-15s %-12s %s\n" "Date" "Type" "Amount" "Balance"
    printf "  %-10s %-15s %-12s %s\n" "----" "----" "------" "-------"

    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    if [[ -f "$txn_file" ]]; then
        local count=0
        while IFS='|' read -r date_time txn_type amount description; do
            if [[ -n "$date_time" ]]; then
                local date_only=$(echo "$date_time" | cut -d' ' -f1)
                local running_bal=$(get_field_from_account "$acc_num" "balance")
                printf "  %-10s %-15s %-12s %s\n" "$date_only" "$txn_type" "$(format_currency "$amount")" "$(format_currency "$running_bal")"
                count=$((count + 1))
                if [[ $count -ge 5 ]]; then
                    break
                fi
            fi
        done < <(tac "$txn_file")
    else
        print_warning "No transactions found."
    fi

    echo ""
    pause
}

get_full_statement() {
    local acc_num="$1"
    local days="${2:-30}"
    clear
    print_header "ACCOUNT STATEMENT (Last $days Days)"
    echo ""

    printf "  %-20s : %s\n" "Account Number" "$acc_num"
    printf "  %-20s : %s\n" "Current Balance" "$(format_currency "$(get_field_from_account "$acc_num" "balance")")"
    echo ""

    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    if [[ -f "$txn_file" ]]; then
        printf "  %-20s %-12s %-15s %s\n" "Date & Time" "Type" "Amount" "Description"
        printf "  %-20s %-12s %-15s %s\n" "------------" "----" "------" "-----------"

        while IFS='|' read -r date_time txn_type amount description; do
            if [[ -n "$date_time" ]]; then
                printf "  %-20s %-12s %-15s %s\n" "$date_time" "$txn_type" "$(format_currency "$amount")" "$description"
            fi
        done < "$txn_file"
    else
        print_warning "No transactions found."
    fi

    echo ""
    pause
}

get_total_deposits() {
    local acc_num="$1"
    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    local total=0

    if [[ -f "$txn_file" ]]; then
        while IFS='|' read -r date_time txn_type amount description; do
            if [[ "$txn_type" == "DEPOSIT" || "$txn_type" == "TRANSFER_IN" ]]; then
                total=$(echo "$total + $amount" | bc -l)
            fi
        done < "$txn_file"
    fi

    echo "$total"
}

get_total_withdrawals() {
    local acc_num="$1"
    local txn_file="$TRANSACTIONS_DIR/${acc_num}.log"
    local total=0

    if [[ -f "$txn_file" ]]; then
        while IFS='|' read -r date_time txn_type amount description; do
            if [[ "$txn_type" == "WITHDRAWAL" || "$txn_type" == "TRANSFER_OUT" ]]; then
                total=$(echo "$total + $amount" | bc -l)
            fi
        done < "$txn_file"
    fi

    echo "$total"
}
