# 🚛 Towly - Towing, Simplified

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green.svg)](https://flutter.dev/)

Modern Uber-like tow truck service app for Kenya. Built with Flutter & Flask.

![Towly Banner](https://via.placeholder.com/1200x400/0A0E1A/00D4FF?text=Towly+-+Towing+Simplified)

## ✨ Features

### 📱 Customer App
- ✅ **Real-time GPS tracking** - Live location with OpenStreetMap
- ✅ **Find nearby drivers** - See available tow trucks on map
- ✅ **Book rides instantly** - Request towing with one tap
- ✅ **Live trip tracking** - Track driver in real-time
- ✅ **Trip history** - View past rides and receipts
- ✅ **Driver ratings** - Rate your experience
- ✅ **M-Pesa ready** - Payment integration placeholder
- ✅ **Offline detection** - Smart connectivity monitoring

### 🚚 Driver App
- ✅ **Online/Offline toggle** - Control availability
- ✅ **Accept rides** - Get notified of nearby requests
- ✅ **Navigation** - Route to customer location
- ✅ **Earnings dashboard** - Track daily/weekly/monthly income
- ✅ **Trip history** - View completed rides
- ✅ **Profile management** - Update vehicle and documents

### 💼 Admin Dashboard
- ✅ **Analytics** - Revenue, trips, user stats
- ✅ **Driver management** - Verify and manage drivers
- ✅ **Customer support** - Handle tickets and issues
- ✅ **Trip monitoring** - View all active/completed trips
- ✅ **Real-time data** - Live updates from database

## 🎨 Design

- **Glassmorphism UI** - Modern frosted glass effects
- **Dark theme** - Optimized for night use
- **Neon accents** - Blue (#00D4FF), Green (#00FF88), Purple (#7B61FF)
- **Smooth animations** - Flutter Animate
- **Uber-like UX** - Industry-standard design patterns

## 🏗️ Tech Stack

### Frontend
- **Flutter 3.0+** - Cross-platform framework
- **Riverpod** - State management
- **GoRouter** - Navigation
- **OpenStreetMap** - FREE maps (no API key!)
- **Geolocator** - GPS tracking
- **Connectivity Plus** - Offline detection

### Backend
- **Flask** - Python web framework
- **SQLite** - Database (upgradable to PostgreSQL)
- **Flask-CORS** - Cross-origin support
- **Flask-Login** - Authentication
- **SQLAlchemy** - ORM

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.0+
- Python 3.8+
- Git

### 1. Clone Repository
```bash
git clone https://github.com/Owen2space/towly.git
cd towly
```

### 2. Setup Flutter App
```bash
flutter pub get
```

### 3. Setup Backend
```bash
cd towly_admin
pip install -r requirements.txt
python app.py
```

Backend runs at: http://localhost:5000

### 4. Run Flutter App

**Desktop/Web:**
```bash
flutter run -d chrome
```

**Mobile (Network accessible):**
```bash
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

Access from phone: `http://YOUR_PC_IP:8080`

## 📱 Testing on Mobile

### iPhone/Android
1. Start web server: `flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0`
2. Find your PC's IP: `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
3. Open browser on phone: `http://192.168.X.X:8080`
4. Grant location permissions
5. Enjoy!

### Build APK (Android)
```bash
flutter build apk --release
```
APK location: `build/app/outputs/flutter-apk/app-release.apk`

## 🗺️ Maps Setup

### Option 1: OpenStreetMap (FREE - Current)
✅ No API key required  
✅ No billing  
✅ Unlimited usage  
✅ Already configured  

### Option 2: Google Maps (Optional)
1. Get API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Add to `android/app/src/main/AndroidManifest.xml`
3. Add to `ios/Runner/AppDelegate.swift`
4. Add to `web/index.html`

See [GOOGLE_MAPS_SETUP.md](GOOGLE_MAPS_SETUP.md) for details.

## 💾 Database

### Sample Data Included
- 5 Drivers (3 verified, 2 online)
- 5 Customers
- 30 Trips (23 completed)
- 5 Support tickets

### Admin Login
- **URL**: http://localhost:5000
- **Username**: `admin`
- **Password**: `admin123`

## 📂 Project Structure

```
towly/
├── lib/
│   ├── core/
│   │   ├── models/          # Data models
│   │   ├── providers/       # Riverpod providers
│   │   ├── router/          # Navigation
│   │   ├── services/        # API & Location services
│   │   └── theme/           # App theme
│   ├── features/
│   │   ├── auth/            # Authentication
│   │   ├── customer/        # Customer features
│   │   ├── driver/          # Driver features
│   │   └── profile/         # Profile & settings
│   ├── widgets/             # Reusable widgets
│   └── main.dart
├── towly_admin/             # Flask backend
│   ├── templates/           # HTML templates
│   ├── instance/            # SQLite database
│   ├── app.py              # Main Flask app
│   └── requirements.txt
├── android/                 # Android config
├── ios/                     # iOS config
├── web/                     # Web config
└── assets/                  # Images, fonts
```

## 🎯 Key Features Explained

### Real-Time Location Tracking
- Updates every 10 seconds
- Smooth marker animations
- Auto-centers on user
- Uber-style pulsing marker

### Offline Detection
- Red banner when disconnected
- Auto-reconnect detection
- Prevents failed API calls
- Retry button available

### Custom Map Markers
- User: Blue pulsing circle
- Drivers: White circles with truck icons
- Driver names displayed
- Smooth entrance animations

## 📊 Performance

- ✅ Efficient tile loading
- ✅ Smooth 60fps animations
- ✅ Low memory usage
- ✅ Fast API responses
- ✅ Optimized for mobile

## 🔐 Security Notes

- API keys should be in environment variables
- Use HTTPS in production
- Implement JWT tokens for auth
- Add rate limiting to API
- Validate all user inputs

## 🚧 Roadmap

- [ ] WebSocket for real-time updates
- [ ] M-Pesa payment integration
- [ ] Push notifications (Firebase)
- [ ] Place autocomplete
- [ ] Route optimization
- [ ] Driver ratings system
- [ ] Trip scheduling
- [ ] Multi-language (Swahili)
- [ ] Offline mode improvements
- [ ] Analytics dashboard

## 📄 Documentation

- [Integration Guide](INTEGRATION_COMPLETE.md)
- [Google Maps Setup](GOOGLE_MAPS_SETUP.md)
- [Real-Time Tracking](REAL_TIME_TRACKING.md)
- [Map Improvements](MAP_IMPROVEMENTS.md)
- [Offline Detection](OFFLINE_DETECTION.md)
- [Architecture](ARCHITECTURE.md)
- [Quick Start](QUICK_START.md)

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Owen2space**
- GitHub: [@Owen2space](https://github.com/Owen2space)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- OpenStreetMap contributors
- Flask community
- Riverpod for state management
- All open-source contributors

## 📞 Support

For support, email support@towly.ke or open an issue on GitHub.

---

**Built with ❤️ for Kenya's towing industry**

⭐ Star this repo if you find it helpful!
