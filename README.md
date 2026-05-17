# ATM Machine Simulator

A comprehensive ATM Machine simulator built with Shell Scripting for academic purposes. This project demonstrates core banking operations and system administration concepts through an interactive command-line interface.

## Features

### Account Management
- Create new bank accounts with unique account numbers
- 4-digit PIN authentication with SHA-256 encryption
- Account types: Savings and Current
- Account lockout after 3 failed PIN attempts

### Banking Operations
- **Cash Withdrawal** - Withdraw funds with daily limits (₹50,000 max)
- **Cash Deposit** - Deposit funds with validation (₹500,000 single deposit limit)
- **Balance Inquiry** - Check available account balance
- **Fund Transfer** - Transfer funds using IMPS/NEFT/RTGS modes
- **Request Money** - Generate and share payment requests
- **Pay Requests** - Pay pending money requests from other users

### Statements & History
- **Mini Statement** - View last 5 transactions
- **Full Statement** - Complete transaction history
- **Notifications** - Transaction alerts and security notifications

### Security Features
- Encrypted PIN storage (SHA-256 hashing)
- Account lockout mechanism
- Failed attempt tracking
- Security event logging
- Input validation and sanitization

## Project Structure

```
atm-machine/
├── atm.sh                    # Main entry point
├── modules/
│   ├── utils.sh              # Utility functions
│   ├── auth.sh               # Authentication module
│   ├── account.sh            # Account management
│   ├── transaction.sh         # Transaction operations
│   ├── transfer.sh            # Fund transfers & requests
│   └── notification.sh       # Notification system
├── config/
│   └── system.cnf            # System configuration
├── data/
│   ├── accounts/             # Account data files
│   ├── transactions/          # Transaction logs
│   └── pending/              # Pending requests
├── LICENSE
├── README.md
└── CONTRIBUTING.md
```

## Requirements

- Bash shell (Linux/macOS) or Git Bash (Windows)
- `bc` calculator for arithmetic operations
- `sha256sum` for PIN hashing (or `shasum` on macOS)

## Installation

```bash
git clone https://github.com/YOUR_USERNAME/atm-machine.git
cd atm-machine
chmod +x atm.sh
```

## Usage

```bash
./atm.sh
```

### Menu Options

**Main Menu:**
1. Create New Account - Register a new bank account
2. Login to Account - Access existing account
3. Exit - Close the application

**Operations Menu (after login):**
1. Cash Withdrawal
2. Cash Deposit
3. Balance Inquiry
4. Fund Transfer
5. Request Money
6. Pay Money Requests
7. Mini Statement
8. Full Statement
9. Account Details
10. Change PIN
11. Notifications
12. Logout

## Configuration

System settings can be modified in `config/system.cnf`:

```bash
SYSTEM_NAME="ATM Machine"
SYSTEM_VERSION="1.0.0"
MAX_PIN_ATTEMPTS=3
SESSION_TIMEOUT=120
MAX_WITHDRAWAL=50000
MAX_TRANSFER=100000
MIN_PIN_LENGTH=4
MAX_PIN_LENGTH=4
```

## Data Storage

All data is stored in flat files within the `data/` directory:

- **Accounts**: `data/accounts/[ACCOUNT_NUMBER].dat`
- **Transactions**: `data/transactions/[ACCOUNT_NUMBER].log`
- **Requests**: `data/pending/[REQUEST_ID].req`

## Security

- PINs are hashed using SHA-256 before storage
- Account locks after 3 consecutive failed login attempts
- All sensitive operations require PIN verification
- Transaction notifications for all account activity

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

Md. Akram Hossain Khandoker Himel [GitHub Profile](https://github.com/sudohimel)

## Acknowledgments

- Inspired by real-world ATM systems
- Built for academic demonstration purposes
- Shell Scripting best practices
