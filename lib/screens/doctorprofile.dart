import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorProfilePage extends StatefulWidget {
  const DoctorProfilePage({super.key});

  @override
  State<DoctorProfilePage> createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  Map<String, dynamic> doctorData = {};
  Map<String, dynamic> userData = {};
  List<Map<String, dynamic>> myAppointments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => isLoading = true);
    
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      // Load user data
      final userResponse = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();
      
      setState(() {
        userData = userResponse;
      });
      
      // Load doctor data
      final doctorInfo = await Supabase.instance.client
          .from('doctors')
          .select()
          .eq('name', userResponse['name'])
          .maybeSingle();
      
      setState(() {
        doctorData = doctorInfo ?? {};
      });
      
      // Load appointments
      final doctorName = doctorInfo?['name'] ?? userResponse['name'];
      if (doctorName != null) {
        final response = await Supabase.instance.client
            .from('doctor_bookings')
            .select()
            .eq('doctor_name', doctorName)
            .order('appointment_date', ascending: false);
        
        setState(() {
          myAppointments = List<Map<String, dynamic>>.from(response);
        });
      }
    }
    
    setState(() => isLoading = false);
  }

  Future<void> updateAppointmentStatus(String id, String status) async {
    await Supabase.instance.client
        .from('doctor_bookings')
        .update({'status': status})
        .eq('id', id);
    
    loadAllData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Appointment marked as $status'), backgroundColor: Colors.green),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Panel', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.blue))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Doctor Profile Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        color: Colors.blue,
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: doctorData['image'] != null && doctorData['image'].toString().isNotEmpty
                                    ? Image.network(
                                        doctorData['image'],
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.person, size: 60, color: Colors.blue);
                                        },
                                      )
                                    : const Icon(Icons.person, size: 60, color: Colors.blue),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              doctorData['name'] ?? userData['name'] ?? 'Doctor',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doctorData['specialty'] ?? 'General Physician',
                              style: const TextStyle(fontSize: 14, color: Colors.white70),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'ID: ${userData['id']?.toString().substring(0, 8) ?? 'N/A'}',
                                style: const TextStyle(fontSize: 11, color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Doctor Information Section
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Doctor Information',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                                ),
                                const SizedBox(height: 12),
                                _infoRow('Email', userData['email'] ?? 'N/A'),
                                _infoRow('Specialty', doctorData['specialty'] ?? 'N/A'),
                                _infoRow('Experience', doctorData['experience'] ?? 'N/A'),
                                _infoRow('Education', doctorData['education'] ?? 'N/A'),
                                _infoRow('Hospital', doctorData['hospital'] ?? 'N/A'),
                                _infoRow('Fee', '\$${doctorData['fees'] ?? 0}'),
                                _infoRow('Availability', doctorData['availability'] ?? 'N/A'),
                                _infoRow('Rating', '${doctorData['rating'] ?? 0} ⭐ (${doctorData['reviews'] ?? 0} reviews)'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Appointments Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Text(
                              'My Appointments',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${myAppointments.length} total',
                                style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      myAppointments.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  Icon(Icons.calendar_today, size: 60, color: Colors.grey.shade400),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No appointments yet',
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: myAppointments.length,
                              itemBuilder: (context, index) {
                                final apt = myAppointments[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade50,
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: const Icon(Icons.person, color: Colors.blue, size: 20),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    apt['user_name'],
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                  ),
                                                  Text(
                                                    apt['user_phone'] ?? 'No phone',
                                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: apt['status'] == 'completed'
                                                    ? Colors.green.shade50
                                                    : apt['status'] == 'cancelled'
                                                        ? Colors.red.shade50
                                                        : Colors.orange.shade50,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                apt['status'] ?? 'pending',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: apt['status'] == 'completed'
                                                      ? Colors.green
                                                      : apt['status'] == 'cancelled'
                                                          ? Colors.red
                                                          : Colors.orange,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Date: ${apt['appointment_date'] ?? 'N/A'}',
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                            ),
                                            const SizedBox(width: 16),
                                            Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Time: ${apt['appointment_time'] ?? 'N/A'}',
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.attach_money, size: 14, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Fee: \$${apt['doctor_fee'] ?? 0}',
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                            ),
                                            const SizedBox(width: 16),
                                            Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                apt['user_address'] ?? 'No address',
                                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        if (apt['status'] == 'pending')
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () => updateAppointmentStatus(apt['id'], 'completed'),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor: Colors.green,
                                                    side: const BorderSide(color: Colors.green),
                                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                                  ),
                                                  child: const Text('Mark Complete'),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () => updateAppointmentStatus(apt['id'], 'cancelled'),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor: Colors.red,
                                                    side: const BorderSide(color: Colors.red),
                                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                                  ),
                                                  child: const Text('Cancel'),
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}