import 'dart:math';

import 'package:flutter/material.dart';


enum HealthStatus {
  optimal,
  good,
  normal,
  warning,
  critical,
}

enum Trend {
  up,
  down,
  stable,
}

enum AppointmentType {
  teleconsultation,
  inPerson,
  emergency,
}

enum AppointmentStatus {
  confirmed,
  pending,
  cancelled,
}

class HealthMetric {
  final String title;
  final String value;
  final String unit;
  final HealthStatus status;
  final IconData icon;
  final Color color;
  final Trend trend;

  const HealthMetric({
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.color,
    required this.trend,
  });
}

class Appointment {
  final String doctor;
  final String specialty;
  final String date;
  final String time;
  final AppointmentType type;
  final AppointmentStatus status;
  final String doctorAvatar;
  final String location;

  const Appointment({
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    required this.type,
    required this.status,
    required this.doctorAvatar,
    required this.location,
  });
}

// ignore: unused_element
class _FuturisticGridPainter extends CustomPainter {
  final AnimationController controller;

  _FuturisticGridPainter({required this.controller});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.02)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 40.0;
    final offset = controller.value * spacing;
    
    // Lignes verticales
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Lignes horizontales animées
    for (double y = 0; y < size.height + offset; y += spacing) {
      canvas.drawLine(
        Offset(0, y - (offset % spacing)),
        Offset(size.width, y - (offset % spacing)),
        paint,
      );
    }

    // Points de connexion
    final dotPaint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += spacing * 2) {
      for (double y = 0; y < size.height; y += spacing * 2) {
        canvas.drawCircle(
          Offset(x + sin(controller.value * 2 * pi + x) * 10, 
                y + cos(controller.value * 2 * pi + y) * 10),
          3 + sin(controller.value * 4 * pi + x + y) * 2,
          dotPaint,
        );
      }
    }

    // Effets de lueur
    final glowPaint = Paint()
      ..color = const Color(0xFF00D9FF).withOpacity(0.05)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    for (int i = 0; i < 3; i++) {
      final x = size.width * 0.5 + 
                sin(controller.value * 2 * pi + i * 1.2) * size.width * 0.2;
      final y = size.height * 0.3 + 
                cos(controller.value * 2 * pi + i * 1.2) * size.height * 0.15;
      
      canvas.drawCircle(
        Offset(x, y),
        40 + sin(controller.value * 3 * pi + i) * 20,
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_FuturisticGridPainter oldDelegate) => true;
}