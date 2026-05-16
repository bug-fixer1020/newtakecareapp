import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'ambulance_details.dart';


class AmbulancePage extends StatefulWidget {
  const AmbulancePage({super.key});

  @override
  State<AmbulancePage> createState() => _AmbulancePageState();
}

class _AmbulancePageState extends State<AmbulancePage> {
  List<Map<String, dynamic>> ambulances = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAmbulances();
  }

  Future<void> fetchAmbulances() async {
    setState(() => isLoading = true);
    
    try {
      final response = await Supabase.instance.client
          .from('ambulance')
          .select()
          .eq('is_available', true)
          .order('rating', ascending: false);
      
      setState(() {
        ambulances = List<Map<String, dynamic>>.from(response);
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
        title: const Text('Ambulance', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.red))
              : ambulances.isEmpty
                  ? const Center(child: Text('No ambulances available'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Ambulance Services',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 16),
                        ...ambulances.map((amb) => AmbulanceCard(ambulance: amb)),
                      ],
                    ),
        ),
      ),
    );
  }
}

class AmbulanceCard extends StatelessWidget {
  final Map<String, dynamic> ambulance;
  const AmbulanceCard({super.key, required this.ambulance});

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
                ambulance['image'] ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.red.shade100,
                    child: const Icon(Icons.local_hospital, size: 40, color: Colors.red),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ambulance['provider_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(ambulance['service_type'] ?? ''),
                  Text('Base: \$${ambulance['base_fee']} + \$${ambulance['per_km_fee']}/km'),
                  Text('Response: ${ambulance['response_time']}'),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AmbulanceDetailsPage(ambulance: ambulance),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Call'),
            ),
          ],
        ),
      ),
    );
  }
}