# 🏗️ Towly Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         TOWLY SYSTEM                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────┐  │
│  │   Customer   │      │    Driver    │      │    Admin     │  │
│  │   Flutter    │      │   Flutter    │      │     Web      │  │
│  │     App      │      │     App      │      │  Dashboard   │  │
│  └──────┬───────┘      └──────┬───────┘      └──────┬───────┘  │
│         │                     │                      │           │
│         └─────────────────────┼──────────────────────┘           │
│                               │                                  │
│                    ┌──────────▼──────────┐                       │
│                    │   Flask Backend     │                       │
│                    │   (REST API)        │                       │
│                    │   Port 5000         │                       │
│                    └──────────┬──────────┘                       │
│                               │                                  │
│                    ┌──────────▼──────────┐                       │
│                    │   SQLite Database   │                       │
│                    │   (towly.db)        │                       │
│                    └─────────────────────┘                       │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              External Services                            │   │
│  ├──────────────────────────────────────────────────────────┤   │
│  │  • Google Maps API (Maps, Geocoding, Directions)         │   │
│  │  • Geolocator (GPS tracking)                             │   │
│  │  • M-Pesa API (Future - Payments)                        │   │
│  │  • Firebase (Future - Push notifications)                │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Flutter App Architecture

### Layer Structure (Clean Architecture)

```
lib/
├── core/                           # Core functionality
│   ├── models/                     # Data models
│   │   ├── driver_model.dart      # Driver entity
│   │   ├── trip_model.dart        # Trip entity
│   │   └── user_model.dart        # User entity
│   │
│   ├── providers/                  # State management
│   │   └── auth_provider.dart     # Authentication state
│   │
│   ├── router/                     # Navigation
│   │   └── app_router.dart        # GoRouter configuration
│   │
│   ├── services/                   # Business logic
│   │   ├── api_service.dart       # Backend API calls
│   │   └── location_service.dart  # GPS & geocoding
│   │
│   ├── theme/                      # Design system
│   │   └── app_theme.dart         # Colors, styles
│   │
│   └── mock/                       # Test data
│       └── mock_data.dart         # Sample data
│
├── features/                       # Feature modules
│   ├── auth/                       # Authentication
│   │   ├── presentation/
│   │   │   └── screens/
│   │   │       ├── splash_screen.dart
│   │   │       ├── role_selection_screen.dart
│   │   │       ├── phone_login_screen.dart
│   │   │       └── otp_screen.dart
│   │
│   ├── customer/                   # Customer features
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   ├── customer_home_screen.dart
│   │   │   │   ├── booking_screen.dart
│   │   │   │   ├── trip_tracking_screen.dart
│   │   │   │   └── trip_history_screen.dart
│   │   │   └── widgets/
│   │   │       ├── real_map_widget.dart
│   │   │       └── driver_nearby_card.dart
│   │
│   ├── driver/                     # Driver features
│   │   ├── presentation/
│   │   │   └── screens/
│   │   │       ├── driver_registration_screen.dart
│   │   │       ├── driver_dashboard_screen.dart
│   │   │       ├── earnings_screen.dart
│   │   │       └── driver_trip_history_screen.dart
│   │
│   └── profile/                    # Profile & settings
│       └── presentation/
│           └── screens/
│               ├── profile_screen.dart
│               ├── edit_profile_screen.dart
│               ├── notifications_screen.dart
│               ├── privacy_security_screen.dart
│               ├── help_support_screen.dart
│               └── about_screen.dart
│
├── widgets/                        # Reusable widgets
│   ├── glass_container.dart       # Glassmorphism container
│   ├── neon_button.dart           # Neon-styled buttons
│   └── skeleton_loader.dart       # Loading skeletons
│
└── main.dart                       # App entry point
```

## Data Flow

### Customer Booking Flow

```
1. User opens app
   ↓
2. customer_home_screen.dart
   ├─→ LocationService.getCurrentPosition()
   │   └─→ Geolocator (GPS)
   │
   ├─→ LocationService.getAddressFromCoordinates()
   │   └─→ Geocoding API
   │
   └─→ ApiService.getNearbyDrivers()
       └─→ Flask: GET /api/mobile/drivers/nearby
           └─→ SQLite: SELECT * FROM drivers WHERE is_online=1
               └─→ Returns: List<Driver>
                   ↓
3. RealMapWidget displays:
   ├─→ User location (blue marker)
   ├─→ Driver locations (green markers)
   └─→ Google Maps (dark theme)
       ↓
4. User taps "Request Tow Truck"
   ↓
5. booking_screen.dart
   ├─→ User enters destination
   ├─→ LocationService.calculateDistance()
   ├─→ LocationService.calculateFare()
   └─→ User confirms
       ↓
6. ApiService.createTrip()
   └─→ Flask: POST /api/mobile/trips/create
       └─→ SQLite: INSERT INTO trips
           └─→ Returns: Trip ID
               ↓
7. Navigate to trip_tracking_screen.dart
   ├─→ Poll ApiService.getTrip() every 5s
   │   └─→ Flask: GET /api/mobile/trips/:id
   │       └─→ Returns: Trip status, driver location
   │
   └─→ Update map with driver position
       ↓
8. Trip completes
   └─→ ApiService.updateTripStatus(status: 'completed', rating: 5)
       └─→ Flask: POST /api/mobile/trips/:id/update
           └─→ SQLite: UPDATE trips SET status='completed'
```

### Driver Flow

```
1. Driver opens app
   ↓
2. driver_dashboard_screen.dart
   ├─→ Toggle online/offline
   │   └─→ ApiService.toggleDriverOnline()
   │       └─→ Flask: POST /api/mobile/driver/:id/toggle-online
   │           └─→ SQLite: UPDATE drivers SET is_online=1
   │
   └─→ Start location tracking
       └─→ LocationService.getPositionStream()
           └─→ Every 10 meters:
               └─→ ApiService.updateDriverLocation()
                   └─→ Flask: POST /api/mobile/driver/:id/location
                       └─→ SQLite: UPDATE drivers SET lat=X, lng=Y
                           ↓
3. New trip request arrives
   ├─→ Driver sees notification
   ├─→ Driver accepts
   └─→ Navigate to customer
       ↓
4. Trip lifecycle:
   ├─→ Status: 'assigned'
   ├─→ Status: 'on_the_way'
   ├─→ Status: 'arrived'
   ├─→ Status: 'in_progress'
   └─→ Status: 'completed'
       ↓
5. Earnings updated
   └─→ earnings_screen.dart shows stats
```

## Backend Architecture

### Flask App Structure

```
towly_admin/
├── app.py                          # Main Flask application
│   ├── Database Models
│   │   ├── Admin
│   │   ├── Driver
│   │   ├── Customer
│   │   ├── Trip
│   │   └── SupportTicket
│   │
│   ├── Admin Routes (Web Dashboard)
│   │   ├── /login
│   │   ├── /dashboard
│   │   ├── /drivers
│   │   ├── /customers
│   │   ├── /trips
│   │   └── /support
│   │
│   └── Mobile API Routes
│       ├── /api/mobile/auth/login
│       ├── /api/mobile/drivers/nearby
│       ├── /api/mobile/trips/create
│       ├── /api/mobile/trips/:id
│       ├── /api/mobile/trips/:id/update
│       ├── /api/mobile/driver/:id/location
│       └── /api/mobile/driver/:id/toggle-online
│
├── templates/                      # HTML templates
│   ├── base.html
│   ├── login.html
│   ├── dashboard.html
│   ├── drivers.html
│   ├── customers.html
│   ├── trips.html
│   └── support.html
│
├── towly.db                        # SQLite database
└── requirements.txt                # Python dependencies
```

### Database Schema

```sql
-- Admin table
CREATE TABLE admin (
    id INTEGER PRIMARY KEY,
    username TEXT UNIQUE,
    password_hash TEXT,
    email TEXT,
    created_at TIMESTAMP
);

-- Driver table
CREATE TABLE driver (
    id INTEGER PRIMARY KEY,
    name TEXT,
    phone TEXT UNIQUE,
    email TEXT,
    vehicle_type TEXT,
    vehicle_plate TEXT,
    vehicle_model TEXT,
    license_number TEXT,
    status TEXT,              -- pending, verified, suspended
    rating REAL,
    total_trips INTEGER,
    is_online BOOLEAN,
    lat REAL,
    lng REAL,
    created_at TIMESTAMP,
    verified_at TIMESTAMP
);

-- Customer table
CREATE TABLE customer (
    id INTEGER PRIMARY KEY,
    name TEXT,
    phone TEXT UNIQUE,
    email TEXT,
    rating REAL,
    total_trips INTEGER,
    created_at TIMESTAMP
);

-- Trip table
CREATE TABLE trip (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    driver_id INTEGER,
    pickup_address TEXT,
    destination_address TEXT,
    distance_km REAL,
    fare REAL,
    status TEXT,              -- pending, assigned, on_the_way, 
                              -- arrived, in_progress, completed, cancelled
    payment_method TEXT,      -- cash, mpesa
    rating REAL,
    created_at TIMESTAMP,
    completed_at TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customer(id),
    FOREIGN KEY (driver_id) REFERENCES driver(id)
);

-- Support Ticket table
CREATE TABLE support_ticket (
    id INTEGER PRIMARY KEY,
    user_id INTEGER,
    user_type TEXT,           -- customer, driver
    subject TEXT,
    message TEXT,
    status TEXT,              -- open, resolved
    created_at TIMESTAMP,
    resolved_at TIMESTAMP
);
```

## State Management (Riverpod)

### Auth State Provider

```dart
// lib/core/providers/auth_provider.dart

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? name;
  final String? phone;
  final String? role;  // 'customer' or 'driver'
}

class AuthNotifier extends StateNotifier<AuthState> {
  // Login, logout, update methods
}
```

### Usage in Screens

```dart
// Read auth state
final auth = ref.watch(authStateProvider);

// Update auth state
ref.read(authStateProvider.notifier).login(
  userId: '1',
  name: 'John Doe',
  phone: '+254712345678',
  role: 'customer',
);
```

## Navigation (GoRouter)

### Route Structure

```dart
// lib/core/router/app_router.dart

final router = GoRouter(
  initialLocation: AppRoutes.splash,
  redirect: (context, state) {
    // Auth guard logic
  },
  routes: [
    // Auth routes
    GoRoute(path: '/splash', builder: (context, state) => SplashScreen()),
    GoRoute(path: '/role-selection', builder: (context, state) => RoleSelectionScreen()),
    GoRoute(path: '/login', builder: (context, state) => PhoneLoginScreen()),
    GoRoute(path: '/otp', builder: (context, state) => OtpScreen()),
    
    // Customer routes
    GoRoute(path: '/customer-home', builder: (context, state) => CustomerHomeScreen()),
    GoRoute(path: '/booking', builder: (context, state) => BookingScreen()),
    GoRoute(path: '/trip-tracking', builder: (context, state) => TripTrackingScreen()),
    
    // Driver routes
    GoRoute(path: '/driver-dashboard', builder: (context, state) => DriverDashboardScreen()),
    GoRoute(path: '/earnings', builder: (context, state) => EarningsScreen()),
    
    // Profile routes
    GoRoute(path: '/profile', builder: (context, state) => ProfileScreen()),
    GoRoute(path: '/edit-profile', builder: (context, state) => EditProfileScreen()),
  ],
);
```

## Design System

### Glassmorphism Implementation

```dart
// lib/widgets/glass_container.dart

Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.1),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: Colors.white.withOpacity(0.2),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 20,
        spreadRadius: 5,
      ),
    ],
  ),
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: child,
  ),
);
```

### Color Palette

```dart
// lib/core/theme/app_theme.dart

class AppTheme {
  // Backgrounds
  static const darkBg = Color(0xFF0A0E1A);
  static const darkSurface = Color(0xFF141B2D);
  static const darkBorder = Color(0xFF1E2A3F);
  
  // Neon accents
  static const neonBlue = Color(0xFF00D4FF);
  static const neonGreen = Color(0xFF00FF88);
  static const neonPurple = Color(0xFF7B61FF);
  
  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF8A9BA8);
}
```

## Performance Optimizations

### 1. Lazy Loading
- Driver list uses `ListView.builder` for efficient scrolling
- Trip history paginated (20 items at a time)

### 2. Caching
- `cached_network_image` for driver avatars
- `shared_preferences` for user session

### 3. Debouncing
- Location updates throttled to every 10 meters
- API calls debounced to prevent spam

### 4. Optimistic Updates
- UI updates immediately, API call in background
- Rollback on error

## Security Considerations

### Current Implementation
- Session-based auth (Flask sessions)
- Phone + OTP login
- HTTPS recommended for production

### Production Recommendations
1. **JWT Tokens** - Replace sessions with JWT
2. **API Rate Limiting** - Prevent abuse
3. **Input Validation** - Sanitize all inputs
4. **HTTPS Only** - Enforce SSL
5. **Environment Variables** - Store secrets securely
6. **Database Encryption** - Encrypt sensitive data
7. **API Key Restrictions** - Restrict Google Maps keys

## Scalability Path

### Current: MVP (SQLite + Flask)
- Good for: 100-1000 users
- Single server
- SQLite database

### Phase 2: Growth (PostgreSQL + Gunicorn)
- Good for: 1000-10,000 users
- PostgreSQL database
- Gunicorn WSGI server
- Nginx reverse proxy

### Phase 3: Scale (Microservices)
- Good for: 10,000+ users
- Separate services:
  - Auth service
  - Trip service
  - Location service
  - Payment service
- Redis for caching
- RabbitMQ for messaging
- Load balancer

### Phase 4: Enterprise (Cloud Native)
- Kubernetes orchestration
- Auto-scaling
- Multi-region deployment
- CDN for static assets
- Real-time with WebSocket clusters

## Testing Strategy

### Unit Tests
- Service layer (API, Location)
- Business logic (fare calculation)
- Utilities

### Widget Tests
- Individual widgets
- Screen layouts
- User interactions

### Integration Tests
- Full user flows
- API integration
- Database operations

### E2E Tests
- Complete booking flow
- Driver acceptance flow
- Payment flow

## Deployment

### Flutter App
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

### Backend
```bash
# Development
python app.py

# Production (Gunicorn)
gunicorn -w 4 -b 0.0.0.0:5000 app:app

# Docker
docker build -t towly-backend .
docker run -p 5000:5000 towly-backend
```

## Monitoring & Analytics

### Recommended Tools
- **Sentry** - Error tracking
- **Firebase Analytics** - User behavior
- **Google Analytics** - Web dashboard
- **Mixpanel** - Event tracking
- **New Relic** - Performance monitoring

---

This architecture provides a solid foundation for a production-ready towing service app! 🚀
