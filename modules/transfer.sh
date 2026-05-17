#!/bin/bash

transfer_funds() {
    local from_acc="$1"
    clear
    print_header "FUND TRANSFER"
    echo ""

    local to_acc=""
    local amount=""
    local transfer_mode=""
    local remark=""

    get_input "Enter Recipient Account Number" to_acc

    if ! validate_account_number "$to_acc"; then
        print_error "Invalid account number format! Must be 10 digits."
        pause
        return 1
    fi

    if [[ "$to_acc" == "$from_acc" ]]; then
        print_error "Cannot transfer to same account!"
        pause
        return 1
    fi

    if ! account_exists "$to_acc"; then
        print_error "Recipient account does not exist!"
        pause
        return 1
    fi

    local recipient_name=$(get_field_from_account "$to_acc" "name")
    print_info "Recipient Name: $recipient_name"
    echo ""

    echo "Transfer Mode:"
    echo "  1. IMPS (Instant - within bank)"
    echo "  2. NEFT (National - 2-4 hours)"
    echo "  3. RTGS (Real-time - for large amounts)"
    local mode_choice=""
    get_input "Select Mode (1/2/3)" mode_choice

    case "$mode_choice" in
        1) transfer_mode="IMPS" ;;
        2) transfer_mode="NEFT" ;;
        3) transfer_mode="RTGS" ;;
        *) transfer_mode="IMPS" ;;
    esac

    echo ""
    get_input "Enter Amount" amount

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

    if (( $(echo "$amount > $MAX_TRANSFER" | bc -l) )); then
        print_error "Maximum transfer limit is $(format_currency "$MAX_TRANSFER")"
        pause
        return 1
    fi

    local from_balance=$(get_field_from_account "$from_acc" "balance")

    if (( $(echo "$amount > $from_balance" | bc -l) )); then
        print_error "Insufficient balance!"
        print_info "Available: $(format_currency "$from_balance")"
        pause
        return 1
    fi

    get_input "Remark (optional, press Enter to skip)" remark
    if [[ -z "$remark" ]]; then
        remark="Fund Transfer"
    fi

    echo ""
    print_info "Transfer Summary:"
    echo "  From Account    : $from_acc"
    echo "  To Account      : $to_acc"
    echo "  Recipient Name  : $recipient_name"
    echo "  Transfer Mode   : $transfer_mode"
    echo "  Amount          : $(format_currency "$amount")"
    echo "  Remark          : $remark"
    echo ""

    local confirm=""
    get_input "Confirm Transfer? (YES/NO)" confirm

    if [[ "$(to_upper "$confirm")" != "YES" ]]; then
        print_info "Transfer cancelled."
        pause
        return 1
    fi

    local new_from_balance=$(echo "$from_balance - $amount" | bc -l)
    update_account_field "$from_acc" "balance" "$new_from_balance"

    local to_balance=$(get_field_from_account "$to_acc" "balance")
    local new_to_balance=$(echo "$to_balance + $amount" | bc -l)
    update_account_field "$to_acc" "balance" "$new_to_balance"

    log_transaction "$from_acc" "TRANSFER_OUT" "$amount" "$transfer_mode to $to_acc - $remark"
    log_transaction "$to_acc" "TRANSFER_IN" "$amount" "$transfer_mode from $from_acc - $remark"

    print_receipt "TRANSFER CONFIRMATION" \
        "Transaction ID" "$(date +%s%N | cut -c1-12)" \
        "From Account" "$from_acc" \
        "To Account" "$to_acc" \
        "Recipient Name" "$recipient_name" \
        "Transfer Mode" "$transfer_mode" \
        "Amount Transferred" "$(format_currency "$amount")" \
        "Remaining Balance" "$(format_currency "$new_from_balance")" \
        "Date & Time" "$(get_current_date)"

    pause
}

request_money() {
    local from_acc="$1"
    clear
    print_header "REQUEST MONEY"
    echo ""

    local to_acc=""
    local amount=""
    local description=""

    get_input "Enter Payer Account Number" to_acc

    if ! validate_account_number "$to_acc"; then
        print_error "Invalid account number format!"
        pause
        return 1
    fi

    if ! account_exists "$to_acc"; then
        print_error "Account does not exist!"
        pause
        return 1
    fi

    get_input "Enter Amount to Request" amount

    if ! validate_number "$amount"; then
        print_error "Invalid amount format!"
        pause
        return 1
    fi

    get_input "Description (optional)" description
    if [[ -z "$description" ]]; then
        description="Money Request"
    fi

    local request_id=$(date +%s%N | cut -c1-12)
    local request_file="$PENDING_DIR/${request_id}.req"

    cat > "$request_file" << EOF
request_id:$request_id
from_account:$from_acc
to_account:$to_acc
amount:$amount
description:$description
status:PENDING
date_created:$(get_current_date)
EOF

    local payer_name=$(get_field_from_account "$to_acc" "name")
    print_success "Money request created successfully!"
    echo ""
    printf "  %-20s : %s\n" "Request ID" "$request_id"
    printf "  %-20s : %s\n" "From (You)" "$from_acc"
    printf "  %-20s : %s\n" "To (Payer)" "$to_acc ($payer_name)"
    printf "  %-20s : %s\n" "Amount" "$(format_currency "$amount")"
    printf "  %-20s : %s\n" "Status" "PENDING"
    echo ""
    print_info "Share Request ID: $request_id with the payer."
    pause
}

pay_requested_money() {
    local acc_num="$1"
    clear
    print_header "PAY MONEY REQUESTS"
    echo ""

    local pending_requests=()
    for req_file in "$PENDING_DIR"/*.req; do
        if [[ -f "$req_file" ]]; then
            local to_account=$(grep "^to_account:" "$req_file" | cut -d':' -f2)
            local status=$(grep "^status:" "$req_file" | cut -d':' -f2)
            if [[ "$to_account" == "$acc_num" && "$status" == "PENDING" ]]; then
                pending_requests+=("$req_file")
            fi
        fi
    done

    if [[ ${#pending_requests[@]} -eq 0 ]]; then
        print_warning "No pending money requests found."
        pause
        return
    fi

    echo "Pending Requests:"
    echo ""
    local index=1
    for req in "${pending_requests[@]}"; do
        local req_id=$(basename "$req" .req)
        local from_acc=$(grep "^from_account:" "$req" | cut -d':' -f2)
        local amount=$(grep "^amount:" "$req" | cut -d':' -f2)
        local desc=$(grep "^description:" "$req" | cut -d':' -f2)
        local from_name=$(get_field_from_account "$from_acc" "name")
        printf "  %d. Request ID: %s\n" "$index" "$req_id"
        printf "     From: %s (%s)\n" "$from_acc" "$from_name"
        printf "     Amount: %s\n" "$(format_currency "$amount")"
        printf "     Description: %s\n" "$desc"
        echo ""
        index=$((index + 1))
    done

    local choice=""
    get_input "Select request to pay (0 to cancel)" choice

    if [[ "$choice" == "0" ]]; then
        print_info "Cancelled."
        pause
        return
    fi

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [[ $choice -lt 1 || $choice -gt ${#pending_requests[@]} ]]; then
        print_error "Invalid selection!"
        pause
        return
    fi

    local selected_req="${pending_requests[$((choice - 1))]}"
    local req_id=$(basename "$selected_req" .req)
    local from_acc=$(grep "^from_account:" "$selected_req" | cut -d':' -f2)
    local amount=$(grep "^amount:" "$selected_req" | cut -d':' -f2)
    local description=$(grep "^description:" "$selected_req" | cut -d':' -f2)

    local balance=$(get_field_from_account "$acc_num" "balance")

    if (( $(echo "$amount > $balance" | bc -l) )); then
        print_error "Insufficient balance for this request!"
        pause
        return
    fi

    local confirm=""
    echo ""
    get_input "Pay $(format_currency "$amount") to $from_acc? (YES/NO)" confirm

    if [[ "$(to_upper "$confirm")" != "YES" ]]; then
        print_info "Payment cancelled."
        pause
        return
    fi

    local new_balance=$(echo "$balance - $amount" | bc -l)
    update_account_field "$acc_num" "balance" "$new_balance"

    local to_balance=$(get_field_from_account "$from_acc" "balance")
    local new_to_balance=$(echo "$to_balance + $amount" | bc -l)
    update_account_field "$from_acc" "balance" "$new_to_balance"

    sed -i 's/^status:PENDING/status:COMPLETED/' "$selected_req"

    log_transaction "$acc_num" "PAYMENT" "$amount" "Payment for request $req_id - $description"
    log_transaction "$from_acc" "RECEIVED" "$amount" "Payment received for request $req_id - $description"

    print_success "Payment completed successfully!"
    pause
}
