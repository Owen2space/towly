import sqlite3
from random import uniform

conn = sqlite3.connect('instance/towly_admin.db')
cursor = conn.cursor()

# User's current location in Sri Lanka
base_lat = 7.523473
base_lng = 80.624386

# Add 3 test drivers near user's location
test_drivers = [
    ('Rajesh Kumar', '+94 77 123 4567', 'Flatbed Tow Truck', 'CAA 1234', 4.8),
    ('Priya Silva', '+94 77 234 5678', 'Wheel-Lift Tow Truck', 'CAB 5678', 4.9),
    ('Anil Fernando', '+94 77 345 6789', 'Integrated Tow Truck', 'CAC 9012', 4.7),
]

for i, (name, phone, vehicle_type, plate, rating) in enumerate(test_drivers):
    # Position drivers within 2-5 km of user's location
    lat = base_lat + uniform(-0.02, 0.02)
    lng = base_lng + uniform(-0.02, 0.02)
    
    email = name.lower().replace(' ', '.') + '@towly.lk'
    
    cursor.execute('''
        INSERT INTO driver (name, phone, email, vehicle_type, vehicle_plate, 
                          vehicle_model, rating, total_trips, status, is_online, 
                          lat, lng, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
    ''', (
        name,
        phone,
        email,
        vehicle_type,
        plate,
        'Isuzu FRR 2020',
        rating,
        50 + i * 10,
        'verified',
        1,  # Online
        lat,
        lng
    ))

conn.commit()
print(f'✅ Added {len(test_drivers)} drivers near your location in Sri Lanka!')
print(f'📍 Base location: {base_lat}, {base_lng}')

# Show the drivers
cursor.execute('SELECT name, lat, lng, is_online FROM driver WHERE is_online = 1 ORDER BY id DESC LIMIT 3')
drivers = cursor.fetchall()
print('\n🚛 Online Drivers:')
for name, lat, lng, online in drivers:
    print(f'  • {name}: ({lat:.6f}, {lng:.6f})')

conn.close()
print('\n✅ Done! Refresh your Flutter app to see the drivers on the map!')
