import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../payment_dialog.dart';



class PrivateHospitalsDetailsPage extends StatelessWidget {
  final Map<String, dynamic> hospital;
  const PrivateHospitalsDetailsPage({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(hospital['hospital_name'] ?? 'Hospital'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    hospital['image'] ?? '',
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: Colors.teal.shade100,
                        child: const Icon(Icons.local_hospital, size: 80, color: Colors.teal),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  hospital['hospital_name'] ?? '',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('${hospital['location']}, ${hospital['city']}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${hospital['rating']} (${hospital['reviews']} reviews)'),
                  ],
                ),
                const SizedBox(height: 20),
                _infoBox('Established', hospital['established'] ?? ''),
                _infoBox('Total Beds', '${hospital['bed_count']}'),
                _infoBox('Doctors', '${hospital['doctors_count']}'),
                _infoBox('Contact', hospital['contact_number'] ?? ''),
                _infoBox('Address', hospital['address'] ?? ''),
                _infoBox('Visiting Hours', hospital['visiting_hours'] ?? ''),
                const SizedBox(height: 16),
                const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(hospital['about'] ?? '', style: const TextStyle(height: 1.5)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showBookingForm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Book Appointment', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoBox(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void _showBookingForm(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final dateController = TextEditingController();
    final serviceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book at ${hospital['hospital_name']}'),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
              const SizedBox(height: 10),
              TextField(controller: serviceController, decoration: const InputDecoration(labelText: 'Service Type', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: dateController, decoration: const InputDecoration(labelText: 'Appointment Date', border: OutlineInputBorder())),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final user = Supabase.instance.client.auth.currentUser;
              showDialog(
                context: context,
                builder: (context) => BkashPaymentDialog(
                  amount: 50.0,
                  bookingType: 'Hospital Appointment',
                  tableName: 'hospital_bookings',
                  bookingData: {
                    'user_name': nameController.text,
                    'user_email': user?.email ?? '',
                    'user_phone': phoneController.text,
                    'hospital_id': hospital['id'],
                    'hospital_name': hospital['hospital_name'],
                    'service_type': serviceController.text,
                    'appointment_date': dateController.text,
                  },
                ),
              );
            },
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }
}