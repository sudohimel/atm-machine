# Contributing to ATM Machine Simulator

Thank you for your interest in contributing to this project!

## How to Contribute

### Reporting Bugs

- Check if the bug has already been reported in Issues
- Create a detailed issue with:
  - Clear description
  - Steps to reproduce
  - Expected vs actual behavior
  - System information (OS, shell version)

### Suggesting Features

- Open an issue with the label "enhancement"
- Describe the feature and its potential benefits
- Provide use cases where possible

### Pull Requests

1. **Fork the Repository**
   ```bash
   git fork https://github.com/YOUR_USERNAME/atm-machine.git
   ```

2. **Create a Feature Branch**
   ```bash
   git checkout -b feature/YourFeatureName
   ```

3. **Make Your Changes**
   - Follow existing code style and conventions
   - Add comments only when necessary for clarity
   - Test your changes thoroughly

4. **Commit Your Changes**
   ```bash
   git commit -m "Add: Your feature description"
   ```

5. **Push to Your Fork**
   ```bash
   git push origin feature/YourFeatureName
   ```

6. **Open a Pull Request**
   - Fill out the PR template
   - Reference any related issues

### Code Guidelines

- Use meaningful variable and function names
- Maintain consistent indentation (4 spaces)
- Keep functions focused and modular
- Validate all user inputs
- Handle errors gracefully
- Do not commit sensitive data or credentials

### Testing

Before submitting:
- Test account creation flow
- Test all transaction types
- Verify PIN change functionality
- Test error handling scenarios
- Check that all modules source correctly

## Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/atm-machine.git

# Navigate to project
cd atm-machine

# Make scripts executable
chmod +x atm.sh modules/*.sh

# Run tests
./atm.sh
```

## Questions?

Feel free to open an issue for any questions about contributing.

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on what is best for the project
- Show empathy towards other contributors

Thank you for making this project better!
