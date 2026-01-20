// lib/pages/appointments_page.dart
import 'package:flutter/material.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rendez-vous'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildAppointmentItem(
            patient: 'Moussa Diallo',
            time: '09:00',
            date: 'Aujourd\'hui',
            type: 'Consultation',
            status: 'Confirmé',
            color: Colors.green,
          ),
          const SizedBox(height: 12),
          _buildAppointmentItem(
            patient: 'Aminata Sow',
            time: '10:30',
            date: 'Aujourd\'hui',
            type: 'Suivi',
            status: 'En attente',
            color: Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildAppointmentItem(
            patient: 'Ibrahima Ndiaye',
            time: '14:15',
            date: 'Demain',
            type: 'Vaccination',
            status: 'Confirmé',
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentItem({
    required String patient,
    required String time,
    required String date,
    required String type,
    required String status,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  patient,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('$time • $date'),
            const SizedBox(height: 4),
            Text(type, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}