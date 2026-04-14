#!/bin/bash

echo "========================================"
echo "  Towly Admin Dashboard"
echo "========================================"
echo ""
echo "Installing dependencies..."
pip install -r requirements.txt
echo ""
echo "Starting server..."
echo ""
echo "Dashboard will be available at:"
echo "http://localhost:5000"
echo ""
echo "Default login:"
echo "Username: admin"
echo "Password: admin123"
echo ""
python app.py
