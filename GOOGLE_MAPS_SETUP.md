# Google Maps Setup Guide for Towly

This guide will help you set up Google Maps API for the Towly app.

## Step 1: Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS**
   - **Maps JavaScript API** (for web)
   - **Geocoding API**
   - **Directions API** (optional, for route optimization)
   - **Places API** (optional, for address autocomplete)

4. Go to **Credentials** → **Create Credentials** → **API Key**
5. Copy your API key

### Restrict Your API Key (Recommended)

For security, restrict your API key:

**For Android:**
- Application restrictions: Android apps
- Add your package name: `com.example.towly`
- Add your SHA-1 certificate fingerprint

**For iOS:**
- Application restrictions: iOS apps
- Add your bundle identifier: `com.example.towly`

**For Web:**
- Application restrictions: HTTP referrers
- Add your domain: `http://localhost:8080/*` (for testing)

## Step 2: Configure Android

Open `android/app/src/main/AndroidManifest.xml` and replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE"/>
```

## Step 3: Configure iOS

1. Open `ios/Runner/AppDelegate.swift`
2. Add the following import at the top:
```swift
import GoogleMaps
```

3. Add this line inside the `application` function (before the return statement):
```swift
GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
```

The complete file should look like:
```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## Step 4: Configure Web

Open `web/index.html` and add this script tag in the `<head>` section:

```html
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_ACTUAL_API_KEY_HERE"></script>
```

## Step 5: Test the Integration

1. Run the app:
```bash
flutter run
```

2. Grant location permissions when prompted

3. You should see:
   - Real Google Maps with dark theme
   - Your current location marker (blue)
   - Nearby driver markers (green)
   - Smooth map animations

## Troubleshooting

### Map shows blank/gray screen
- Check that your API key is correct
- Verify that Maps SDK is enabled in Google Cloud Console
- Check for errors in the console/logcat

### "This page can't load Google Maps correctly"
- Your API key might be restricted
- Check billing is enabled in Google Cloud Console
- Verify the API key has the correct restrictions

### Location not working
- Grant location permissions in device settings
- Check that location services are enabled
- For iOS, add location usage descriptions in `Info.plist`

### Android build fails
- Run `flutter clean`
- Run `flutter pub get`
- Rebuild the app

## Cost Considerations

Google Maps API has a free tier:
- **$200 free credit per month**
- Maps SDK: $7 per 1,000 loads
- Geocoding: $5 per 1,000 requests
- Directions: $5 per 1,000 requests

For a small app, you'll likely stay within the free tier.

## Alternative: Use Mock Data for Testing

If you don't want to set up Google Maps yet, the app will fall back to:
- Default Nairobi location (Westlands)
- Mock driver data
- Basic map functionality

You can test the full app flow without Google Maps API.

## Next Steps

After setting up Google Maps:

1. **Test on real device** - Location works better on physical devices
2. **Add route optimization** - Use Directions API for better routes
3. **Add place autocomplete** - Use Places API for address search
4. **Monitor usage** - Check Google Cloud Console for API usage

## Support

If you encounter issues:
1. Check the [Google Maps Flutter documentation](https://pub.dev/packages/google_maps_flutter)
2. Review [Google Maps Platform documentation](https://developers.google.com/maps/documentation)
3. Check the Flutter console for error messages
