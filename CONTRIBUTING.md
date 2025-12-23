# Contributing to AI Trading Analyzer

Thank you for considering contributing to AI Trading Analyzer! This document provides guidelines for contributing to the project.

## Table of Contents
- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)

## Code of Conduct

This project adheres to a code of conduct. By participating, you are expected to uphold this code. Please report unacceptable behavior to the project maintainers.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues. When creating a bug report, include:

- **Clear title and description**
- **Steps to reproduce**
- **Expected vs actual behavior**
- **Screenshots** (if applicable)
- **Environment details** (OS, Flutter version, device)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion:

- **Use a clear and descriptive title**
- **Provide detailed description** of the proposed functionality
- **Explain why this enhancement would be useful**
- **Include mockups or examples** if applicable

### Pull Requests

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Development Setup

### Prerequisites

- Flutter SDK 3.8.1+
- Dart 3.8.1+
- Android Studio / Xcode (for mobile development)
- Zerodha Kite API credentials
- Google Gemini API key

### Setup Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/sabireem/AI-trading-analyzer.git
   cd AI-trading-analyzer
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure environment:**
   
   Create `.env` file in the project root:
   ```env
   KITE_API_KEY=your_kite_api_key_here
   KITE_API_SECRET=your_kite_api_secret_here
   GEMINI_API_KEY=your_gemini_api_key_here
   REDIRECT_URL=tradingapp://kite
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## Pull Request Process

1. **Update documentation** - Update README.md if you've changed functionality
2. **Follow coding standards** - Ensure your code follows project conventions
3. **Test thoroughly** - Add/update tests as needed
4. **Update CHANGELOG.md** - Document your changes
5. **Request review** - Wait for maintainer review and address feedback

### Commit Message Guidelines

- Use present tense ("Add feature" not "Added feature")
- Use imperative mood ("Move cursor to..." not "Moves cursor to...")
- Limit first line to 72 characters
- Reference issues and PRs when relevant

Example:
```
Add WebSocket support for real-time quotes

- Implement WebSocket connection manager
- Add live price streaming to dashboard
- Update UI to display real-time data

Fixes #123
```

## Coding Standards

### Dart/Flutter Conventions

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused
- Use `const` constructors when possible

### Code Organization

```
lib/
├── config/          # App configuration
├── core/            # Core business logic
│   ├── services/    # API services
│   ├── models/      # Data models
│   └── utils/       # Utilities
├── features/        # Feature modules
│   └── feature_name/
│       ├── screens/
│       ├── widgets/
│       └── providers/
└── shared/          # Shared components
```

### Documentation

- Add doc comments to all public APIs
- Include examples in complex functions
- Update README for new features
- Document breaking changes

### Testing

- Write unit tests for business logic
- Add widget tests for UI components
- Ensure integration tests pass
- Aim for >80% code coverage

## Questions?

Feel free to open an issue for discussion or clarification!

---

Thank you for contributing! 🎉
