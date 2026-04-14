# 🚛 Towly Admin Dashboard

> Web-based admin panel for managing Towly tow truck operations

---

## Features

### 📊 Dashboard
- Real-time stats (drivers, customers, trips, revenue)
- Weekly revenue chart
- Pending driver verifications
- Open support tickets
- Recent trips overview

### 👨‍✈️ Driver Management
- View all drivers (verified, pending, suspended)
- Driver detail pages with full info
- **Verify drivers** — approve pending registrations
- **Suspend drivers** — temporarily disable accounts
- View driver trip history and ratings
- Track online/offline status

### 👥 Customer Management
- View all customers
- Customer profiles with trip history
- Total trips and spending analytics

### 🚗 Trip Management
- View all trips (completed, active, cancelled)
- Filter by status
- Trip details with route, fare, payment method
- Real-time trip tracking

### 💬 Support System
- View support tickets
- Filter by status (open, in progress, resolved)
- Priority levels (low, medium, high, urgent)
- **Resolve tickets** with one click
- Link tickets to customers/drivers/trips

---

## Tech Stack

- **Backend**: Flask (Python)
- **Database**: SQLite
- **Auth**: Flask-Login
- **UI**: Glassmorphism design matching Towly mobile app
- **No frontend framework** — pure HTML/CSS for simplicity

---

## Installation

### 1. Install Python dependencies

```bash
cd towly_admin
pip install -r requirements.txt
```

### 2. Run the application

```bash
python app.py
```

The server will start at `http://localhost:5000`

### 3. Login

**Default credentials:**
- Username: `admin`
- Password: `admin123`

⚠️ **Change these in production!**

---

## Database Schema

### Tables

| Table | Description |
|-------|-------------|
| `admin` | Admin users (owners, admins) |
| `driver` | Tow truck drivers |
| `customer` | App customers |
| `trip` | Towing trips |
| `support_ticket` | Customer support tickets |

### Sample Data

The app auto-generates sample data on first run:
- 5 drivers (3 verified, 2 pending)
- 5 customers
- 30 trips (mix of completed/cancelled)
- 5 support tickets

---

## API Endpoints

### Authentication
- `GET /login` — Login page
- `POST /login` — Submit login
- `GET /logout` — Logout

### Dashboard
- `GET /` — Main dashboard
- `GET /api/stats` — JSON stats (for auto-refresh)

### Drivers
- `GET /drivers` — List drivers
- `GET /drivers/<id>` — Driver detail
- `POST /drivers/<id>/verify` — Verify driver
- `POST /drivers/<id>/suspend` — Suspend driver

### Customers
- `GET /customers` — List customers
- `GET /customers/<id>` — Customer detail

### Trips
- `GET /trips` — List trips
- `GET /trips/<id>` — Trip detail

### Support
- `GET /support` — List tickets
- `POST /support/<id>/resolve` — Resolve ticket

---

## Production Deployment

### 1. Change Secret Key

Edit `app.py`:
```python
app.config['SECRET_KEY'] = 'your-secure-random-key-here'
```

### 2. Use Production Database

Replace SQLite with PostgreSQL/MySQL:
```python
app.config['SQLALCHEMY_DATABASE_URI'] = 'postgresql://user:pass@host/db'
```

### 3. Use Production Server

Install gunicorn:
```bash
pip install gunicorn
```

Run:
```bash
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```

### 4. Set up HTTPS

Use nginx as reverse proxy with SSL certificate.

---

## Security Notes

- ✅ Passwords are hashed with Werkzeug
- ✅ Login required for all admin routes
- ✅ CSRF protection via Flask-Login
- ⚠️ Change default admin password
- ⚠️ Use HTTPS in production
- ⚠️ Set strong SECRET_KEY

---

## Connecting to Flutter App

The admin dashboard uses the same database schema as the Flutter app would use with Firebase/REST API.

**To integrate:**

1. Replace mock data in Flutter app with API calls to this backend
2. Add REST API endpoints to `app.py` for mobile app
3. Use JWT tokens for mobile authentication
4. Deploy backend to cloud (Heroku, AWS, DigitalOcean)

---

## Screenshots

### Dashboard
- Stats cards with glassmorphism
- Weekly revenue chart
- Pending verifications
- Recent trips

### Driver Management
- Verify/suspend drivers
- View ratings and trip history
- Track online status

### Support
- Ticket management
- Priority levels
- One-click resolution

---

Made with ❤️ for Kenya 🇰🇪
