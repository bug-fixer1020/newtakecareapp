import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'medical_equipment_details.dart';

class MedicalEquipmentPage extends StatefulWidget {
  const MedicalEquipmentPage({super.key});

  @override
  State<MedicalEquipmentPage> createState() => _MedicalEquipmentPageState();
}

class _MedicalEquipmentPageState extends State<MedicalEquipmentPage> {
  List<Map<String, dynamic>> equipment = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEquipment();
  }

  Future<void> fetchEquipment() async {
    setState(() => isLoading = true);
    
    try {
      final response = await Supabase.instance.client
          .from('medical_equipment')
          .select()
          .eq('is_available', true)
          .order('rating', ascending: false);
      
      setState(() {
        equipment = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Equipment', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.blue))
              : equipment.isEmpty
                  ? const Center(child: Text('No equipment found'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Medical Equipment',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 16),
                        ...equipment.map((item) => EquipmentCard(equipment: item)),
                      ],
                    ),
        ),
      ),
    );
  }
}

class EquipmentCard extends StatelessWidget {
  final Map<String, dynamic> equipment;
  const EquipmentCard({super.key, required this.equipment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                equipment['image'] ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.blue.shade100,
                    child: const Icon(Icons.medical_services, size: 40, color: Colors.blue),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(equipment['equipment_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(equipment['category'] ?? ''),
                  Text('\$${equipment['price']}', style: const TextStyle(color: Colors.blue)),
                  Text('Stock: ${equipment['stock_quantity']}', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MedicalEquipmentDetailsPage(equipment: equipment),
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