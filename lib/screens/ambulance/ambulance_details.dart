import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../payment_dialog.dart';


class AmbulanceDetailsPage extends StatelessWidget {
  final Map<String, dynamic> ambulance;
  const AmbulanceDetailsPage({super.key, required this.ambulance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ambulance['provider_name'] ?? 'Ambulance'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.red,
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
                    ambulance['image'] ?? '',
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        color: Colors.red.shade100,
                        child: const Icon(Icons.local_taxi, size: 80, color: Colors.red),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ambulance['provider_name'] ?? '',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  ambulance['service_type'] ?? '',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${ambulance['rating']} (${ambulance['reviews']} reviews)'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Available 24/7', style: TextStyle(color: Colors.green, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _infoBox('Base Fee', '\$${ambulance['base_fee']}'),
                _infoBox('Per KM Fee', '\$${ambulance['per_km_fee']}/km'),
                _infoBox('Response Time', ambulance['response_time'] ?? ''),
                _infoBox('Vehicle Type', ambulance['vehicle_type'] ?? ''),
                _infoBox('Coverage Area', ambulance['coverage_area'] ?? ''),
                _infoBox('Contact', ambulance['contact_number'] ?? ''),
                const SizedBox(height: 16),
                const Text('About Service', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(ambulance['about'] ?? '', style: const TextStyle(height: 1.5)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showBookingForm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Book Ambulance', style: TextStyle(fontSize: 16)),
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
    final pickupController = TextEditingController();
    final dropoffController = TextEditingController();
    final distanceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book ${ambulance['provider_name']}'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
                const SizedBox(height: 10),
                TextField(controller: pickupController, decoration: const InputDecoration(labelText: 'Pickup Address', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: dropoffController, decoration: const InputDecoration(labelText: 'Drop-off Address', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: distanceController, decoration: const InputDecoration(labelText: 'Distance (KM)', border: OutlineInputBorder()), keyboardType: TextInputType.number),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final distance = double.parse(distanceController.text);
              final totalFee = (ambulance['base_fee'] as num).toDouble() + (ambulance['per_km_fee'] as num).toDouble() * distance;
              Navigator.pop(context);
              final user = Supabase.instance.client.auth.currentUser;
              showDialog(
                context: context,
                builder: (context) => BkashPaymentDialog(
                  amount: totalFee,
                  bookingType: 'Ambulance Service',
                  tableName: 'ambulance_bookings',
                  bookingData: {
                    'user_name': nameController.text,
                    'user_email': user?.email ?? '',
                    'user_phone': phoneController.text,
                    'pickup_address': pickupController.text,
                    'dropoff_address': dropoffController.text,
                    'ambulance_id': ambulance['id'],
                    'provider_name': ambulance['provider_name'],
                    'base_fee': ambulance['base_fee'],
                    'per_km_fee': ambulance['per_km_fee'],
                    'distance_km': distance,
                    'total_fee': totalFee,
                  },
                ),
              );
            },
            child: const Text('Calculate & Pay'),
          ),
        ],
      ),
    );
  }
}