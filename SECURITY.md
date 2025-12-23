# Security Policy

## Supported Versions

We release patches for security vulnerabilities. Currently supported versions:

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please send an email to the project maintainers with:

- Type of vulnerability
- Full paths of source file(s) related to the vulnerability
- Location of the affected source code (tag/branch/commit or direct URL)
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the vulnerability

You should receive a response within 48 hours. If the issue is confirmed, we will release a patch as soon as possible.

## Security Best Practices for Users

1. **API Keys**: Never commit API keys to version control
2. **Environment Variables**: Always use `.env` file for sensitive data
3. **Updates**: Keep the app and dependencies updated
4. **Credentials**: Use strong passwords for your trading accounts
5. **Network**: Use secure connections when trading
6. **Device**: Keep your device secure with lock screen and encryption

## Known Security Considerations

- API keys are stored using platform-specific encryption
- All API communication uses HTTPS
- OAuth tokens are securely managed
- User credentials are never stored in plaintext

## Responsible Disclosure

We kindly ask you to:
- Give us reasonable time to fix vulnerabilities before public disclosure
- Make a good faith effort to avoid privacy violations and data destruction
- Not exploit vulnerabilities beyond what's necessary to demonstrate the issue
