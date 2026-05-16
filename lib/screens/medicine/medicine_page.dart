import 'package:flutter/material.dart';

import 'medicinedetails.dart';

class MedicinePage extends StatelessWidget {
  const MedicinePage({super.key});

  final List<Map<String, dynamic>> medicines = const [
    {'name': 'Paracetamol', 'price': 5.99, 'type': 'Pain Relief', 'image': ''},
    {'name': 'Antibiotic', 'price': 12.99, 'type': 'Antibiotic', 'image': ''},
    {'name': 'Vitamin C', 'price': 8.99, 'type': 'Supplements', 'image': ''},
    {'name': 'Cough Syrup', 'price': 6.99, 'type': 'Cold & Cough', 'image': ''},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Our Medicines',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 16),
              ...medicines.map((med) => MedicineCard(medicine: med)),
            ],
          ),
        ),
      ),
    );
  }
}

class MedicineCard extends StatelessWidget {
  final Map<String, dynamic> medicine;
  const MedicineCard({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.medication, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(medicine['type']),
                  Text('\$${medicine['price']}', style: const TextStyle(color: Colors.blue)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MedicineDetailsPage(medicine: medicine),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('View'),
            ),
          ],
        ),
      ),
    );
  }
}