# AI Trading Analyzer 📱💹🤖

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.8.1+-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Windows%20%7C%20macOS-blue)
![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)

**A powerful cross-platform trading application powered by AI**

Integrates Zerodha Kite API for real-time market data and Google Gemini AI for intelligent trading analysis.

[Features](#-features) • [Installation](#-installation) • [Documentation](#-documentation) • [Contributing](#-contributing) • [License](#-license)

</div>

---

## 🌟 Features

### 🔐 Secure Authentication
- OAuth 2.0 integration with Zerodha Kite
- Platform-specific encrypted storage
- Automatic session management

### 📊 Real-Time Market Data
- Live stock quotes and OHLC data
- Historical candlestick charts
- Portfolio holdings and positions tracking
- Real-time P&L calculations

### 🤖 AI-Powered Analysis
- **Gemini AI Integration** for stock analysis
- Technical indicator analysis (RSI, MACD, EMA, Bollinger Bands)
- Interactive chat assistant with streaming responses
- Portfolio insights and recommendations
- Market sentiment analysis

### 💼 Portfolio Management
- Track holdings and positions
- Real-time P&L monitoring
- Detailed position analysis
- Quick action buttons for trading

### 📈 Trading Operations
- Place market, limit, and stop-loss orders
- Modify and cancel existing orders
- Order history and status tracking
- Multi-segment trading support (Equity, F&O, Currency, Commodity)

### 🎨 Modern UI/UX
- Beautiful dark theme optimized for trading
- Profit/loss color coding (green/red)
- Smooth animations and transitions
- Responsive layouts for all screen sizes
- Platform-adaptive navigation

## 📸 Screenshots

<div align="center">

### Login Screen
![Login Screen](screenshots/login.png)

### Dashboard
![Dashboard](screenshots/dashboard.png)

### AI Chat Assistant
![AI Chat](screenshots/ai_chat.png)

</div>

## 🚀 Installation

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.8.1 or higher) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart SDK** (3.8.1 or higher) - Comes with Flutter
- **Android Studio** or **Xcode** (for mobile development)
- **Git** - [Install Git](https://git-scm.com/downloads)

### API Credentials Required

1. **Zerodha Kite API**
   - Register at [kite.trade](https://kite.trade)
   - Create an app and get API Key & Secret
   - Cost: ₹2,000/month

2. **Google Gemini API**
   - Get free API key from [Google AI Studio](https://aistudio.google.com/app/apikey)
   - Free tier available with rate limits

### Setup Instructions

1. **Clone the repository**

   ```bash
   git clone https://github.com/sabireem/AI-trading-analyzer.git
   cd AI-trading-analyzer
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure API credentials**

   Create a `.env` file in the project root:

   ```env
   KITE_API_KEY=your_kite_api_key_here
   KITE_API_SECRET=your_kite_api_secret_here
   GEMINI_API_KEY=your_gemini_api_key_here
   REDIRECT_URL=tradingapp://kite
   ```

   > ⚠️ **IMPORTANT**: Never commit the `.env` file to version control!

4. **Run the app**

   ```bash
   # For Android (requires Android device/emulator)
   flutter run -d android

   # For iOS (requires macOS with Xcode)
   flutter run -d ios

   # For Windows
   flutter run -d windows

   # For macOS (requires macOS)
   flutter run -d macos
   ```

### Building for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires macOS)
flutter build ios --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release
```

## 📚 Documentation

### Project Structure

```
lib/
├── main.dart                           # App entry point
├── config/
│   ├── app_config.dart                 # Environment configuration
│   └── theme.dart                      # App theme & colors
├── core/
│   ├── services/
│   │   ├── kite_service.dart           # Zerodha Kite API integration
│   │   ├── gemini_service.dart         # Google Gemini AI integration
│   │   └── storage_service.dart        # Secure credential storage
│   ├── models/
│   │   ├── portfolio_model.dart        # Portfolio & Holdings models
│   │   ├── stock_quote_model.dart      # Stock quote data model
│   │   ├── order_model.dart            # Trading order model
│   │   └── position_model.dart         # Position tracking model
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── screens/
│   │   │   └── login_screen.dart       # Login & OAuth screen
│   │   └── providers/
│   │       └── auth_provider.dart      # Authentication state
│   ├── dashboard/
│   │   ├── screens/
│   │   │   └── dashboard_screen.dart   # Main portfolio dashboard
│   │   └── providers/
│   │       └── dashboard_provider.dart # Dashboard state
│   └── ai_analysis/
│       ├── screens/
│       │   └── ai_chat_screen.dart     # AI chat interface
│       └── providers/
│           └── ai_provider.dart        # AI chat state
└── shared/
    └── widgets/                        # Reusable UI components
```

### Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter 3.8.1+** | Cross-platform UI framework |
| **Dart 3.8.1+** | Programming language |
| **Provider** | State management |
| **Dio** | HTTP client for API calls |
| **Google Generative AI** | Gemini AI integration |
| **flutter_secure_storage** | Encrypted credential storage |
| **web_socket_channel** | Real-time data streaming |
| **fl_chart** | Interactive charts |
| **Syncfusion Charts** | Advanced charting |

### Key Features Implementation

#### Authentication Flow
1. User taps "Login with Kite"
2. Browser opens Kite OAuth page
3. User authorizes the app
4. OAuth callback returns request token
5. App exchanges token for access token
6. Access token stored securely

#### AI Analysis Flow
1. User asks question or requests analysis
2. App gathers relevant data (portfolio, market data, indicators)
3. Structured prompt sent to Gemini AI
4. Streaming response displayed in real-time
5. Chat history maintained

## ⚠️ Disclaimer

**IMPORTANT**: This app provides AI-generated analysis which is **NOT** SEBI-registered financial advice. Key points:

- ✋ AI analysis is for informational purposes only
- 📚 Always conduct your own research
- 👨‍💼 Consult certified financial advisors before trading
- ⚖️ Past performance doesn't guarantee future results
- 💰 Trading involves substantial risk of loss

## 🔒 Security

- **Encrypted Storage**: API tokens stored using platform-specific encryption
- **Environment Variables**: Sensitive data in `.env` file (git-ignored)
- **HTTPS Only**: All API communication over secure connections
- **No Plain Text**: Credentials never stored in plain text

For security concerns, see [SECURITY.md](SECURITY.md).

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Quick Start for Contributors

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Commit your changes (`git commit -m 'Add amazing feature'`)
5. Push to the branch (`git push origin feature/amazing-feature`)
6. Open a Pull Request

### Development Workflow

```bash
# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Check for outdated dependencies
flutter pub outdated
```

## 🗺️ Roadmap

- [ ] **Phase 1: Core Enhancements**
  - [ ] WebSocket integration for live prices
  - [ ] Advanced charting with technical indicators
  - [ ] Watchlist management
  
- [ ] **Phase 2: User Experience**
  - [ ] Push notifications for price alerts
  - [ ] Biometric authentication
  - [ ] Multi-language support
  
- [ ] **Phase 3: Advanced Features**
  - [ ] Options chain analysis
  - [ ] Backtesting framework
  - [ ] Social trading features
  
- [ ] **Phase 4: AI Enhancements**
  - [ ] Pattern recognition from charts
  - [ ] Predictive analytics
  - [ ] Sentiment analysis from news

See [CHANGELOG.md](CHANGELOG.md) for version history.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📧 Contact & Support

- **Issues**: [GitHub Issues](https://github.com/sabireem/AI-trading-analyzer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/sabireem/AI-trading-analyzer/discussions)
- **Email**: sabireem@example.com

## 🌟 Star History

If you find this project useful, please consider giving it a star! ⭐

## 🙏 Acknowledgments

- **Zerodha** for the Kite Connect API
- **Google** for Gemini AI
- **Flutter Team** for the amazing framework
- **Open Source Community** for dependencies and inspiration

## 📊 Project Stats

![GitHub stars](https://img.shields.io/github/stars/sabireem/AI-trading-analyzer?style=social)
![GitHub forks](https://img.shields.io/github/forks/sabireem/AI-trading-analyzer?style=social)
![GitHub issues](https://img.shields.io/github/issues/sabireem/AI-trading-analyzer)
![GitHub pull requests](https://img.shields.io/github/issues-pr/sabireem/AI-trading-analyzer)

---

<div align="center">

**Built with ❤️ by [Sabir Eem](https://github.com/sabireem)**

If this project helped you, consider buying me a coffee! ☕

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-Support-yellow?logo=buy-me-a-coffee)](https://buymeacoffee.com/sabireem)

</div>
