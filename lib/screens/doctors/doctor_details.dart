import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../payment_dialog.dart';


class DoctorDetailsPage extends StatelessWidget {
  final Map<String, dynamic> doctor;
  const DoctorDetailsPage({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(doctor['name'] ?? 'Doctor Details'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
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
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Image.network(
                      doctor['image'] ?? '',
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 120,
                          height: 120,
                          color: Colors.blue.shade100,
                          child: const Icon(Icons.person, size: 60, color: Colors.blue),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Text(
                        doctor['name'] ?? '',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        doctor['specialty'] ?? '',
                        style: TextStyle(color: Colors.blue.shade700, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text('${doctor['rating']} (${doctor['reviews']} reviews)'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _infoBox('Consultation Fee', '\$${doctor['fees']}'),
                _infoBox('Experience', doctor['experience'] ?? ''),
                _infoBox('Education', doctor['education'] ?? ''),
                _infoBox('Hospital', doctor['hospital'] ?? ''),
                _infoBox('Availability', doctor['availability'] ?? ''),
                const SizedBox(height: 16),
                const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(doctor['about'] ?? '', style: const TextStyle(height: 1.5)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showBookingForm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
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
    final addressController = TextEditingController();
    final dateController = TextEditingController();
    final timeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book ${doctor['name']}'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dateController,
                  decoration: const InputDecoration(labelText: 'Appointment Date (YYYY-MM-DD)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(labelText: 'Appointment Time', border: OutlineInputBorder()),
                ),
              ],
            ),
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
                  amount: (doctor['fees'] as num).toDouble(),
                  bookingType: 'Doctor Appointment',
                  tableName: 'doctor_bookings',
                  bookingData: {
                    'user_name': nameController.text,
                    'user_email': user?.email ?? '',
                    'user_phone': phoneController.text,
                    'user_address': addressController.text,
                    'doctor_id': doctor['id'],
                    'doctor_name': doctor['name'],
                    'doctor_fee': doctor['fees'],
                    'appointment_date': dateController.text,
                    'appointment_time': timeController.text,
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