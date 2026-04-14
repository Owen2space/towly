"""
Towly Admin Dashboard
Flask web application for managing drivers, customers, and trips
"""
from flask import Flask, render_template, request, redirect, url_for, flash, jsonify
from flask_sqlalchemy import SQLAlchemy
from flask_login import LoginManager, UserMixin, login_user, logout_user, login_required, current_user
from flask_cors import CORS
from werkzeug.security import generate_password_hash, check_password_hash
from datetime import datetime, timedelta
import os

app = Flask(__name__)
app.config['SECRET_KEY'] = 'towly-admin-secret-key-change-in-production'
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///towly_admin.db'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

# Enable CORS for Flutter web app
CORS(app, resources={
    r"/api/*": {
        "origins": "*",
        "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
        "allow_headers": ["Content-Type"]
    }
})

db = SQLAlchemy(app)
login_manager = LoginManager()
login_manager.init_app(app)
login_manager.login_view = 'login'

# ═══════════════════════════════════════════════════════════════════════════
# DATABASE MODELS
# ═══════════════════════════════════════════════════════════════════════════

class Admin(UserMixin, db.Model):
    """Admin users who can access the dashboard"""
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True, nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(200), nullable=False)
    role = db.Column(db.String(20), default='admin')  # admin or owner
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    def set_password(self, password):
        self.password_hash = generate_password_hash(password)

    def check_password(self, password):
        return check_password_hash(self.password_hash, password)


class Driver(db.Model):
    """Tow truck drivers"""
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    phone = db.Column(db.String(20), unique=True, nullable=False)
    email = db.Column(db.String(120))
    id_number = db.Column(db.String(50))
    license_number = db.Column(db.String(50))
    vehicle_type = db.Column(db.String(100))
    vehicle_plate = db.Column(db.String(20))
    vehicle_model = db.Column(db.String(100))
    rating = db.Column(db.Float, default=5.0)
    total_trips = db.Column(db.Integer, default=0)
    status = db.Column(db.String(20), default='pending')  # pending, verified, suspended
    is_online = db.Column(db.Boolean, default=False)
    lat = db.Column(db.Float)  # Driver latitude
    lng = db.Column(db.Float)  # Driver longitude
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    verified_at = db.Column(db.DateTime)
    trips = db.relationship('Trip', backref='driver', lazy=True)


class Customer(db.Model):
    """App customers"""
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    phone = db.Column(db.String(20), unique=True, nullable=False)
    email = db.Column(db.String(120))
    total_trips = db.Column(db.Integer, default=0)
    total_spent = db.Column(db.Float, default=0.0)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    trips = db.relationship('Trip', backref='customer', lazy=True)


class Trip(db.Model):
    """Towing trips"""
    id = db.Column(db.Integer, primary_key=True)
    customer_id = db.Column(db.Integer, db.ForeignKey('customer.id'), nullable=False)
    driver_id = db.Column(db.Integer, db.ForeignKey('driver.id'))
    pickup_address = db.Column(db.String(200), nullable=False)
    destination_address = db.Column(db.String(200), nullable=False)
    distance_km = db.Column(db.Float, nullable=False)
    fare = db.Column(db.Float, nullable=False)
    status = db.Column(db.String(20), default='searching')  # searching, assigned, completed, cancelled
    payment_method = db.Column(db.String(20))  # cash, mpesa
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    completed_at = db.Column(db.DateTime)
    customer_rating = db.Column(db.Float)


class SupportTicket(db.Model):
    """Customer support tickets"""
    id = db.Column(db.Integer, primary_key=True)
    customer_id = db.Column(db.Integer, db.ForeignKey('customer.id'))
    driver_id = db.Column(db.Integer, db.ForeignKey('driver.id'))
    trip_id = db.Column(db.Integer, db.ForeignKey('trip.id'))
    subject = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text, nullable=False)
    status = db.Column(db.String(20), default='open')  # open, in_progress, resolved
    priority = db.Column(db.String(20), default='medium')  # low, medium, high, urgent
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    resolved_at = db.Column(db.DateTime)


# ═══════════════════════════════════════════════════════════════════════════
# LOGIN MANAGER
# ═══════════════════════════════════════════════════════════════════════════

@login_manager.user_loader
def load_user(user_id):
    return Admin.query.get(int(user_id))


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - AUTHENTICATION
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/login', methods=['GET', 'POST'])
def login():
    if current_user.is_authenticated:
        return redirect(url_for('dashboard'))
    
    if request.method == 'POST':
        username = request.form.get('username')
        password = request.form.get('password')
        admin = Admin.query.filter_by(username=username).first()
        
        if admin and admin.check_password(password):
            login_user(admin)
            return redirect(url_for('dashboard'))
        else:
            flash('Invalid username or password', 'error')
    
    return render_template('login.html')


@app.route('/logout')
@login_required
def logout():
    logout_user()
    return redirect(url_for('login'))


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - DASHBOARD
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/')
@login_required
def dashboard():
    """Main dashboard with stats"""
    # Get stats
    total_drivers = Driver.query.count()
    verified_drivers = Driver.query.filter_by(status='verified').count()
    pending_drivers = Driver.query.filter_by(status='pending').count()
    online_drivers = Driver.query.filter_by(is_online=True).count()
    
    total_customers = Customer.query.count()
    
    total_trips = Trip.query.count()
    completed_trips = Trip.query.filter_by(status='completed').count()
    active_trips = Trip.query.filter(Trip.status.in_(['searching', 'assigned'])).count()
    
    total_revenue = db.session.query(db.func.sum(Trip.fare)).filter_by(status='completed').scalar() or 0
    
    # Recent trips
    recent_trips = Trip.query.order_by(Trip.created_at.desc()).limit(10).all()
    
    # Pending driver verifications
    pending_verifications = Driver.query.filter_by(status='pending').order_by(Driver.created_at.desc()).limit(5).all()
    
    # Open support tickets
    open_tickets = SupportTicket.query.filter_by(status='open').order_by(SupportTicket.created_at.desc()).limit(5).all()
    
    # Weekly revenue chart data
    weekly_revenue = []
    for i in range(7):
        date = datetime.utcnow().date() - timedelta(days=6-i)
        revenue = db.session.query(db.func.sum(Trip.fare)).filter(
            db.func.date(Trip.completed_at) == date,
            Trip.status == 'completed'
        ).scalar() or 0
        weekly_revenue.append({'day': date.strftime('%a'), 'revenue': float(revenue)})
    
    return render_template('dashboard.html',
                         total_drivers=total_drivers,
                         verified_drivers=verified_drivers,
                         pending_drivers=pending_drivers,
                         online_drivers=online_drivers,
                         total_customers=total_customers,
                         total_trips=total_trips,
                         completed_trips=completed_trips,
                         active_trips=active_trips,
                         total_revenue=total_revenue,
                         recent_trips=recent_trips,
                         pending_verifications=pending_verifications,
                         open_tickets=open_tickets,
                         weekly_revenue=weekly_revenue)


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - DRIVERS
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/drivers')
@login_required
def drivers():
    """List all drivers"""
    status_filter = request.args.get('status', 'all')
    
    query = Driver.query
    if status_filter != 'all':
        query = query.filter_by(status=status_filter)
    
    drivers = query.order_by(Driver.created_at.desc()).all()
    return render_template('drivers.html', drivers=drivers, status_filter=status_filter)


@app.route('/drivers/<int:driver_id>')
@login_required
def driver_detail(driver_id):
    """Driver detail page"""
    driver = Driver.query.get_or_404(driver_id)
    driver_trips = Trip.query.filter_by(driver_id=driver_id).order_by(Trip.created_at.desc()).limit(20).all()
    return render_template('driver_detail.html', driver=driver, trips=driver_trips)


@app.route('/drivers/<int:driver_id>/verify', methods=['POST'])
@login_required
def verify_driver(driver_id):
    """Verify a driver"""
    driver = Driver.query.get_or_404(driver_id)
    driver.status = 'verified'
    driver.verified_at = datetime.utcnow()
    db.session.commit()
    flash(f'Driver {driver.name} has been verified', 'success')
    return redirect(url_for('driver_detail', driver_id=driver_id))


@app.route('/drivers/<int:driver_id>/suspend', methods=['POST'])
@login_required
def suspend_driver(driver_id):
    """Suspend a driver"""
    driver = Driver.query.get_or_404(driver_id)
    driver.status = 'suspended'
    db.session.commit()
    flash(f'Driver {driver.name} has been suspended', 'warning')
    return redirect(url_for('driver_detail', driver_id=driver_id))


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - CUSTOMERS
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/customers')
@login_required
def customers():
    """List all customers"""
    customers = Customer.query.order_by(Customer.created_at.desc()).all()
    return render_template('customers.html', customers=customers)


@app.route('/customers/<int:customer_id>')
@login_required
def customer_detail(customer_id):
    """Customer detail page"""
    customer = Customer.query.get_or_404(customer_id)
    customer_trips = Trip.query.filter_by(customer_id=customer_id).order_by(Trip.created_at.desc()).limit(20).all()
    return render_template('customer_detail.html', customer=customer, trips=customer_trips)


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - TRIPS
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/trips')
@login_required
def trips():
    """List all trips"""
    status_filter = request.args.get('status', 'all')
    
    query = Trip.query
    if status_filter != 'all':
        query = query.filter_by(status=status_filter)
    
    trips = query.order_by(Trip.created_at.desc()).limit(100).all()
    return render_template('trips.html', trips=trips, status_filter=status_filter)


@app.route('/trips/<int:trip_id>')
@login_required
def trip_detail(trip_id):
    """Trip detail page"""
    trip = Trip.query.get_or_404(trip_id)
    return render_template('trip_detail.html', trip=trip)


# ═══════════════════════════════════════════════════════════════════════════
# ROUTES - SUPPORT
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/support')
@login_required
def support():
    """Support tickets"""
    status_filter = request.args.get('status', 'all')
    
    query = SupportTicket.query
    if status_filter != 'all':
        query = query.filter_by(status=status_filter)
    
    tickets = query.order_by(SupportTicket.created_at.desc()).all()
    return render_template('support.html', tickets=tickets, status_filter=status_filter)


@app.route('/support/<int:ticket_id>/resolve', methods=['POST'])
@login_required
def resolve_ticket(ticket_id):
    """Resolve a support ticket"""
    ticket = SupportTicket.query.get_or_404(ticket_id)
    ticket.status = 'resolved'
    ticket.resolved_at = datetime.utcnow()
    db.session.commit()
    flash('Ticket resolved', 'success')
    return redirect(url_for('support'))


# ═══════════════════════════════════════════════════════════════════════════
# API ENDPOINTS (for real-time updates)
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/api/stats')
@login_required
def api_stats():
    """Get current stats as JSON"""
    return jsonify({
        'drivers': {
            'total': Driver.query.count(),
            'online': Driver.query.filter_by(is_online=True).count(),
            'verified': Driver.query.filter_by(status='verified').count(),
        },
        'customers': {
            'total': Customer.query.count(),
        },
        'trips': {
            'total': Trip.query.count(),
            'active': Trip.query.filter(Trip.status.in_(['searching', 'assigned'])).count(),
            'completed_today': Trip.query.filter(
                db.func.date(Trip.completed_at) == datetime.utcnow().date(),
                Trip.status == 'completed'
            ).count(),
        }
    })


# ═══════════════════════════════════════════════════════════════════════════
# MOBILE APP API ENDPOINTS
# ═══════════════════════════════════════════════════════════════════════════

@app.route('/api/mobile/auth/login', methods=['POST'])
def mobile_login():
    """Mobile app login (phone + OTP)"""
    data = request.get_json()
    phone = data.get('phone')
    role = data.get('role', 'customer')
    
    # In production, verify OTP here
    # For now, just create/get user
    
    if role == 'customer':
        customer = Customer.query.filter_by(phone=phone).first()
        if not customer:
            customer = Customer(
                name=data.get('name', 'Towly User'),
                phone=phone,
                email=data.get('email')
            )
            db.session.add(customer)
            db.session.commit()
        
        return jsonify({
            'success': True,
            'user_id': customer.id,
            'role': 'customer',
            'name': customer.name,
            'phone': customer.phone
        })
    else:
        driver = Driver.query.filter_by(phone=phone).first()
        if not driver:
            driver = Driver(
                name=data.get('name', 'Towly Driver'),
                phone=phone,
                email=data.get('email'),
                status='pending'
            )
            db.session.add(driver)
            db.session.commit()
        
        return jsonify({
            'success': True,
            'user_id': driver.id,
            'role': 'driver',
            'name': driver.name,
            'phone': driver.phone,
            'status': driver.status,
            'is_registered': driver.status != 'pending'
        })


@app.route('/api/mobile/drivers/nearby', methods=['GET'])
def get_nearby_drivers():
    """Get nearby online drivers"""
    lat = request.args.get('lat', type=float, default=-1.2921)
    lng = request.args.get('lng', type=float, default=36.8219)
    radius = request.args.get('radius', type=float, default=10.0)
    
    # Get all online verified drivers
    drivers = Driver.query.filter_by(is_online=True, status='verified').all()
    
    result = []
    for driver in drivers:
        # In production, calculate actual distance from lat/lng
        # For now, use mock distance
        from random import uniform
        distance = round(uniform(0.5, 5.0), 1)
        
        result.append({
            'id': driver.id,
            'name': driver.name,
            'phone': driver.phone,
            'vehicle_type': driver.vehicle_type,
            'vehicle_plate': driver.vehicle_plate,
            'vehicle_model': driver.vehicle_model,
            'rating': driver.rating,
            'total_trips': driver.total_trips,
            'distance_km': distance,
            'lat': lat + uniform(-0.01, 0.01),  # Mock nearby location
            'lng': lng + uniform(-0.01, 0.01)
        })
    
    return jsonify({'drivers': result})


@app.route('/api/mobile/trips/create', methods=['POST'])
def create_trip():
    """Create a new trip"""
    data = request.get_json()
    
    trip = Trip(
        customer_id=data['customer_id'],
        pickup_address=data['pickup_address'],
        destination_address=data['destination_address'],
        distance_km=data['distance_km'],
        fare=data['fare'],
        payment_method=data.get('payment_method', 'cash'),
        status='searching'
    )
    db.session.add(trip)
    db.session.commit()
    
    # Auto-assign nearest driver (simplified)
    nearest_driver = Driver.query.filter_by(is_online=True, status='verified').first()
    if nearest_driver:
        trip.driver_id = nearest_driver.id
        trip.status = 'assigned'
        db.session.commit()
    
    return jsonify({
        'success': True,
        'trip_id': trip.id,
        'status': trip.status,
        'driver': {
            'id': nearest_driver.id,
            'name': nearest_driver.name,
            'phone': nearest_driver.phone,
            'vehicle_plate': nearest_driver.vehicle_plate,
            'rating': nearest_driver.rating
        } if nearest_driver else None
    })


@app.route('/api/mobile/trips/<int:trip_id>', methods=['GET'])
def get_trip(trip_id):
    """Get trip details"""
    trip = Trip.query.get_or_404(trip_id)
    
    return jsonify({
        'id': trip.id,
        'customer': {
            'id': trip.customer.id,
            'name': trip.customer.name,
            'phone': trip.customer.phone
        },
        'driver': {
            'id': trip.driver.id,
            'name': trip.driver.name,
            'phone': trip.driver.phone,
            'vehicle_plate': trip.driver.vehicle_plate,
            'vehicle_type': trip.driver.vehicle_type,
            'rating': trip.driver.rating
        } if trip.driver else None,
        'pickup_address': trip.pickup_address,
        'destination_address': trip.destination_address,
        'distance_km': trip.distance_km,
        'fare': trip.fare,
        'status': trip.status,
        'payment_method': trip.payment_method,
        'created_at': trip.created_at.isoformat(),
        'completed_at': trip.completed_at.isoformat() if trip.completed_at else None
    })


@app.route('/api/mobile/trips/<int:trip_id>/update', methods=['POST'])
def update_trip_status(trip_id):
    """Update trip status"""
    trip = Trip.query.get_or_404(trip_id)
    data = request.get_json()
    
    trip.status = data.get('status', trip.status)
    if trip.status == 'completed':
        trip.completed_at = datetime.utcnow()
        trip.customer_rating = data.get('rating')
    
    db.session.commit()
    
    return jsonify({'success': True, 'status': trip.status})


@app.route('/api/mobile/driver/<int:driver_id>/location', methods=['POST'])
def update_driver_location(driver_id):
    """Update driver's real-time location"""
    driver = Driver.query.get_or_404(driver_id)
    data = request.get_json()
    
    # In production, store location in a separate table or Redis
    # For now, just acknowledge
    
    return jsonify({'success': True})


@app.route('/api/mobile/driver/<int:driver_id>/toggle-online', methods=['POST'])
def toggle_driver_online(driver_id):
    """Toggle driver online/offline status"""
    driver = Driver.query.get_or_404(driver_id)
    data = request.get_json()
    
    driver.is_online = data.get('is_online', not driver.is_online)
    db.session.commit()
    
    return jsonify({'success': True, 'is_online': driver.is_online})


# ═══════════════════════════════════════════════════════════════════════════
# DATABASE INITIALIZATION
# ═══════════════════════════════════════════════════════════════════════════

def init_db():
    """Initialize database with sample data"""
    with app.app_context():
        db.create_all()
        
        # Create default admin if none exists
        if not Admin.query.first():
            admin = Admin(username='admin', email='admin@towly.ke', role='owner')
            admin.set_password('admin123')
            db.session.add(admin)
            
            # Add sample data
            from random import randint, choice, uniform
            from datetime import timedelta
            
            # Sample drivers
            driver_names = ['James Mwangi', 'Peter Kamau', 'Samuel Ochieng', 'David Njoroge', 'Grace Wanjiku']
            # Set drivers in Nairobi, Kenya (Westlands area)
            base_lat, base_lng = -1.2674, 36.8070  # Westlands, Nairobi
            
            for i, name in enumerate(driver_names):
                driver = Driver(
                    name=name,
                    phone=f'+254 7{randint(10000000, 99999999)}',
                    email=f'{name.lower().replace(" ", ".")}@example.com',
                    id_number=f'{randint(10000000, 99999999)}',
                    license_number=f'DL{randint(100000, 999999)}',
                    vehicle_type=choice(['Flatbed Tow Truck', 'Wheel-Lift Tow Truck', 'Integrated Tow Truck']),
                    vehicle_plate=f'KC{chr(65+i)} {randint(100, 999)}{chr(65+randint(0,25))}',
                    vehicle_model=choice(['Isuzu FRR 2020', 'Mitsubishi Canter 2019', 'Toyota Dyna 2021']),
                    rating=round(uniform(4.5, 5.0), 1),
                    total_trips=randint(50, 300),
                    status='verified' if i < 3 else 'pending',
                    is_online=i < 2,
                    lat=base_lat + uniform(-0.05, 0.05),  # Within ~5km radius of Westlands
                    lng=base_lng + uniform(-0.05, 0.05),
                    created_at=datetime.utcnow() - timedelta(days=randint(30, 365))
                )
                db.session.add(driver)
            
            # Sample customers
            customer_names = ['Alex Kamau', 'Mary Wanjiru', 'John Omondi', 'Sarah Akinyi', 'Michael Kipchoge']
            for name in customer_names:
                customer = Customer(
                    name=name,
                    phone=f'+254 7{randint(10000000, 99999999)}',
                    email=f'{name.lower().replace(" ", ".")}@example.com',
                    total_trips=randint(1, 20),
                    total_spent=round(uniform(800, 15000), 2),
                    created_at=datetime.utcnow() - timedelta(days=randint(10, 200))
                )
                db.session.add(customer)
            
            db.session.commit()
            
            # Sample trips
            customers = Customer.query.all()
            drivers = Driver.query.filter_by(status='verified').all()
            
            for _ in range(30):
                trip = Trip(
                    customer_id=choice(customers).id,
                    driver_id=choice(drivers).id if randint(0, 1) else None,
                    pickup_address=choice(['Westlands', 'Karen', 'Kilimani', 'CBD', 'Parklands']) + ', Nairobi',
                    destination_address=choice(['Industrial Area', 'Ngong Road', 'Mombasa Road', 'Thika Road']) + ' Garage',
                    distance_km=round(uniform(2, 25), 1),
                    fare=round(uniform(800, 4500), 2),
                    status=choice(['completed', 'completed', 'completed', 'cancelled']),
                    payment_method=choice(['cash', 'mpesa']),
                    created_at=datetime.utcnow() - timedelta(days=randint(0, 30)),
                    customer_rating=round(uniform(3.5, 5.0), 1) if randint(0, 1) else None
                )
                if trip.status == 'completed':
                    trip.completed_at = trip.created_at + timedelta(hours=randint(1, 3))
                db.session.add(trip)
            
            # Sample support tickets
            for _ in range(5):
                ticket = SupportTicket(
                    customer_id=choice(customers).id,
                    subject=choice(['Payment issue', 'Driver complaint', 'App not working', 'Fare dispute']),
                    description='Sample support ticket description',
                    status=choice(['open', 'open', 'in_progress']),
                    priority=choice(['low', 'medium', 'high']),
                    created_at=datetime.utcnow() - timedelta(days=randint(0, 10))
                )
                db.session.add(ticket)
            
            db.session.commit()
            print('✓ Database initialized with sample data')
            print('✓ Default admin created: username=admin, password=admin123')


if __name__ == '__main__':
    init_db()
    app.run(debug=True, host='0.0.0.0', port=5000)
