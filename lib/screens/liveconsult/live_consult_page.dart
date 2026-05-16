import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'live_consult_details.dart';


class LiveConsultPage extends StatefulWidget {
  const LiveConsultPage({super.key});

  @override
  State<LiveConsultPage> createState() => _LiveConsultPageState();
}

class _LiveConsultPageState extends State<LiveConsultPage> {
  List<Map<String, dynamic>> doctors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    setState(() => isLoading = true);
    
    try {
      final response = await Supabase.instance.client
          .from('liveconsult')
          .select()
          .eq('is_online', true)
          .order('rating', ascending: false);
      
      setState(() {
        doctors = List<Map<String, dynamic>>.from(response);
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
        title: const Text('Live Consult', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.green))
              : doctors.isEmpty
                  ? const Center(child: Text('No doctors online'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Live Video Consultation',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 16),
                        ...doctors.map((doctor) => LiveCard(doctor: doctor)),
                      ],
                    ),
        ),
      ),
    );
  }
}

class LiveCard extends StatelessWidget {
  final Map<String, dynamic> doctor;
  const LiveCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: Image.network(
                    doctor['image'] ?? '',
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 70,
                        height: 70,
                        color: Colors.green.shade100,
                        child: const Icon(Icons.person, size: 40, color: Colors.green),
                      );
                    },
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(doctor['specialty'] ?? '', style: const TextStyle(fontSize: 13)),
                  Text('\$${doctor['fees']} per consult'),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LiveConsultDetailsPage(doctor: doctor),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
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