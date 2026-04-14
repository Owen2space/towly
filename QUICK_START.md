# 🚀 Towly Quick Start Guide

Get your Towly app running in 10 minutes!

## ⚡ Super Quick Setup (Without Google Maps)

Want to test the app immediately without setting up Google Maps? You can!

### 1. Start Backend
```bash
cd towly_admin
python app.py
```

### 2. Run App
```bash
flutter run -d chrome
# or
flutter run -d android
```

### 3. Login
- Choose **Customer** or **Driver**
- Enter any phone: `+254712345678`
- Enter any OTP: `123456`

**That's it!** The app will use:
- Default Nairobi location
- Mock driver data from backend
- All features work except real GPS

---

## 🗺️ Full Setup (With Google Maps)

For real GPS and maps, follow these steps:

### Step 1: Get Google Maps API Key (5 min)

1. Go to https://console.cloud.google.com/
2. Create a new project
3. Enable these APIs:
   - Maps SDK for Android
   - Maps SDK for iOS  
   - Maps JavaScript API
   - Geocoding API
4. Go to **Credentials** → **Create API Key**
5. Copy your API key

### Step 2: Add API Key to 3 Files (2 min)

**File 1:** `android/app/src/main/AndroidManifest.xml`
```xml
<!-- Find this line and replace YOUR_GOOGLE_MAPS_API_KEY -->
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"/>
```

**File 2:** `ios/Runner/AppDelegate.swift`
```swift
// Find this line and replace YOUR_GOOGLE_MAPS_API_KEY
GMSServices.provideAPIKey("AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX")
```

**File 3:** `web/index.html`
```html
<!-- Find this line and replace YOUR_GOOGLE_MAPS_API_KEY -->
<script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"></script>
```

### Step 3: Run the App
```bash
flutter run
```

**Grant location permissions when prompted!**

---

## 📱 Testing on Your Phone

### Option 1: Web Version (Easiest)

1. Start Flutter web server:
```bash
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0
```

2. Find your PC's IP address:
   - **Windows**: Run `ipconfig` in CMD
   - **Mac/Linux**: Run `ifconfig` or `ip addr`
   - Look for something like `192.168.1.X`

3. On your phone, open browser and go to:
```
http://192.168.1.X:8080
```

### Option 2: Android APK

1. Build APK:
```bash
flutter build apk --release
```

2. APK location:
```
build/app/outputs/flutter-apk/app-release.apk
```

3. Transfer to phone and install

### Option 3: iOS (Requires Mac + Xcode)

1. Connect iPhone
2. Run:
```bash
flutter run -d ios
```

---

## 🔧 Testing with Real Backend

If testing on phone, update the backend URL:

**File:** `lib/core/services/api_service.dart`

```dart
// Change from:
static const String baseUrl = 'http://localhost:5000/api/mobile';

// To your PC's IP:
static const String baseUrl = 'http://192.168.1.X:5000/api/mobile';
```

Make sure:
- Flask backend is running on your PC
- Phone and PC are on same WiFi network
- Firewall allows port 5000

---

## ✅ What Should Work

After setup, you should see:

### Customer Side
- ✅ Real Google Maps (dark theme)
- ✅ Your current location (blue marker)
- ✅ Nearby drivers (green markers)
- ✅ Your address displayed
- ✅ "Request Tow Truck" button
- ✅ Driver cards with distance
- ✅ My Location button (animates to you)
- ✅ Trip history
- ✅ Profile & settings

### Driver Side
- ✅ Online/Offline toggle
- ✅ Dashboard with earnings
- ✅ Trip history
- ✅ Profile management

### Admin Dashboard
- ✅ Login at http://localhost:5000
- ✅ Username: `admin`
- ✅ Password: `admin123`
- ✅ View drivers, customers, trips
- ✅ Verify drivers
- ✅ Support tickets

---

## 🐛 Common Issues

### "No supported devices connected"
```bash
# Add web support
flutter create --platforms=web .

# Or Android
flutter create --platforms=android .
```

### Map shows blank/gray
- Check API key is correct
- Verify APIs are enabled in Google Cloud
- Check browser console for errors

### "No drivers nearby"
- Make sure Flask backend is running
- Check backend created sample data (should see logs)
- Try refreshing (pull down on driver list)

### Location not working
- Grant location permissions
- Enable location services on device
- Check console for permission errors

### Backend connection fails
- Verify Flask is running: http://localhost:5000
- Check firewall isn't blocking port 5000
- For phone testing, use PC's IP address

---

## 🎯 Test Checklist

- [ ] App launches without errors
- [ ] Map loads (dark theme)
- [ ] Location marker appears
- [ ] Address shows correctly
- [ ] Drivers appear on map
- [ ] Driver cards show in bottom sheet
- [ ] "My Location" button works
- [ ] Can navigate to booking screen
- [ ] Can view trip history
- [ ] Can access profile settings
- [ ] Backend responds (check Flask logs)

---

## 📚 Next Steps

Once everything works:

1. **Customize** - Update colors, branding, default location
2. **Enhance** - Add real-time tracking, notifications
3. **Deploy** - Set up production backend
4. **Integrate** - Add M-Pesa payments
5. **Launch** - Submit to app stores

---

## 🆘 Need Help?

1. **Check logs**:
   - Flutter: Terminal where you ran `flutter run`
   - Backend: Terminal where you ran `python app.py`
   - Browser: Open DevTools (F12) → Console

2. **Read docs**:
   - `INTEGRATION_COMPLETE.md` - What's implemented
   - `GOOGLE_MAPS_SETUP.md` - Detailed Maps setup
   - `README.md` - Full documentation

3. **Common fixes**:
   ```bash
   # Clean and rebuild
   flutter clean
   flutter pub get
   flutter run
   
   # Reset backend
   cd towly_admin
   rm towly.db  # Deletes database
   python app.py  # Recreates with sample data
   ```

---

## 🎉 You're Ready!

Your Towly app is fully functional with:
- ✅ Real Google Maps
- ✅ Live location tracking
- ✅ Backend API integration
- ✅ Professional UI/UX
- ✅ Admin dashboard

Just add your Google Maps API key and start testing! 🚀

**Pro Tip**: Start without Google Maps to test the flow, then add Maps for the full experience.
