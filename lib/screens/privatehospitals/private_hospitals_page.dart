import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'private_hospitals_details.dart';


class PrivateHospitalsPage extends StatefulWidget {
  const PrivateHospitalsPage({super.key});

  @override
  State<PrivateHospitalsPage> createState() => _PrivateHospitalsPageState();
}

class _PrivateHospitalsPageState extends State<PrivateHospitalsPage> {
  List<Map<String, dynamic>> hospitals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHospitals();
  }

  Future<void> fetchHospitals() async {
    setState(() => isLoading = true);
    
    try {
      final response = await Supabase.instance.client
          .from('private_hospitals')
          .select()
          .eq('is_available', true)
          .order('rating', ascending: false);
      
      setState(() {
        hospitals = List<Map<String, dynamic>>.from(response);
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
        title: const Text('Private Hospitals', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.teal))
              : hospitals.isEmpty
                  ? const Center(child: Text('No hospitals found'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Hospitals in Sylhet',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 16),
                        ...hospitals.map((hospital) => HospitalCard(hospital: hospital)),
                      ],
                    ),
        ),
      ),
    );
  }
}

class HospitalCard extends StatelessWidget {
  final Map<String, dynamic> hospital;
  const HospitalCard({super.key, required this.hospital});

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
                hospital['image'] ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 70,
                    height: 70,
                    color: Colors.teal.shade100,
                    child: const Icon(Icons.local_hospital, size: 40, color: Colors.teal),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hospital['hospital_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(hospital['location'] ?? ''),
                  Text('${hospital['bed_count']} beds | ${hospital['doctors_count']} doctors'),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(' ${hospital['rating']} (${hospital['reviews']})'),
                    ],
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PrivateHospitalsDetailsPage(hospital: hospital),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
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