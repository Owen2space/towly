import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Map placeholder — replace with GoogleMap widget when API key is configured
/// Shows a styled dark map-like background with driver pins
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF0D1B2A),
      child: Stack(
        children: [
          // Grid lines (simulating map roads)
          CustomPaint(
            size: Size(
              MediaQuery.of(context).size.width,
              MediaQuery.of(context).size.height,
            ),
            painter: _MapGridPainter(),
          ),

          // Simulated road lines
          ..._buildRoads(context),

          // Driver pins
          ..._buildDriverPins(context),

          // User location pin
          _buildUserPin(context),

          // Map attribution
          Positioned(
            bottom: 320,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '© Towly Maps',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRoads(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return [
      // Horizontal roads
      Positioned(
        top: h * 0.3,
        left: 0,
        right: 0,
        child: Container(height: 3, color: const Color(0xFF1E3A5F)),
      ),
      Positioned(
        top: h * 0.5,
        left: 0,
        right: 0,
        child: Container(height: 5, color: const Color(0xFF1E3A5F)),
      ),
      Positioned(
        top: h * 0.65,
        left: 0,
        right: 0,
        child: Container(height: 2, color: const Color(0xFF1A2F4A)),
      ),
      // Vertical roads
      Positioned(
        top: 0,
        bottom: 0,
        left: w * 0.3,
        child: Container(width: 3, color: const Color(0xFF1E3A5F)),
      ),
      Positioned(
        top: 0,
        bottom: 0,
        left: w * 0.6,
        child: Container(width: 5, color: const Color(0xFF1E3A5F)),
      ),
      Positioned(
        top: 0,
        bottom: 0,
        left: w * 0.8,
        child: Container(width: 2, color: const Color(0xFF1A2F4A)),
      ),
    ];
  }

  List<Widget> _buildDriverPins(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final positions = [
      Offset(w * 0.2, h * 0.25),
      Offset(w * 0.7, h * 0.35),
      Offset(w * 0.45, h * 0.2),
      Offset(w * 0.8, h * 0.55),
    ];

    return positions.map((pos) {
      return Positioned(
        left: pos.dx - 16,
        top: pos.dy - 16,
        child: _DriverPin(),
      );
    }).toList();
  }

  Widget _buildUserPin(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Positioned(
      left: w * 0.5 - 20,
      top: h * 0.42,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.neonBlue.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.neonBlue, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.neonBlue.withOpacity(0.4),
                  blurRadius: 16,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.person_pin_circle_rounded,
              color: AppTheme.neonBlue,
              size: 22,
            ),
          ),
          Container(
            width: 2,
            height: 12,
            color: AppTheme.neonBlue,
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppTheme.neonBlue,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppTheme.neonGreen.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.neonGreen, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neonGreen.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.local_shipping_rounded,
        color: AppTheme.neonGreen,
        size: 16,
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F2030)
      ..strokeWidth = 0.5;

    const spacing = 40.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
