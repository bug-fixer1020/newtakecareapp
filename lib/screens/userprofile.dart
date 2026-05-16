import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic> userData = {};
  List<Map<String, dynamic>> myBookings = [];
  bool isLoading = true;
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadMyBookings();
  }

  Future<void> loadUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();
      setState(() {
        userData = response;
      });
    }
  }

  Future<void> loadMyBookings() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final doctorBookings = await Supabase.instance.client
          .from('doctor_bookings')
          .select()
          .eq('user_id', user.id);
      
      final ambulanceBookings = await Supabase.instance.client
          .from('ambulance_bookings')
          .select()
          .eq('user_id', user.id);
      
      final hospitalBookings = await Supabase.instance.client
          .from('hospital_bookings')
          .select()
          .eq('user_id', user.id);
      
      final equipmentBookings = await Supabase.instance.client
          .from('equipment_bookings')
          .select()
          .eq('user_id', user.id);
      
      final medicineBookings = await Supabase.instance.client
          .from('medicine_bookings')
          .select()
          .eq('user_id', user.id);
      
      final liveBookings = await Supabase.instance.client
          .from('liveconsult_bookings')
          .select()
          .eq('user_id', user.id);
      
      setState(() {
        myBookings = [
          ...doctorBookings,
          ...ambulanceBookings,
          ...hospitalBookings,
          ...equipmentBookings,
          ...medicineBookings,
          ...liveBookings,
        ].map((e) => e as Map<String, dynamic>).toList();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(color: Colors.blue)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.blue,
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.person, size: 50, color: Colors.blue),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              userData['name'] ?? 'User',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            Text(
                              userData['email'] ?? '',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Role: ${userData['role'] ?? 'user'}',
                                style: const TextStyle(color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const TabBar(
                        tabs: [
                          Tab(text: 'My Bookings'),
                          Tab(text: 'Account'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            myBookings.isEmpty
                                ? const Center(child: Text('No bookings found'))
                                : ListView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: myBookings.length,
                                    itemBuilder: (context, index) {
                                      final booking = myBookings[index];
                                      return Card(
                                        margin: const EdgeInsets.only(bottom: 12),
                                        child: ListTile(
                                          leading: const Icon(Icons.bookmark, color: Colors.blue),
                                          title: Text(booking['doctor_name'] ?? booking['provider_name'] ?? booking['hospital_name'] ?? booking['equipment_name'] ?? 'Booking'),
                                          subtitle: Text('Status: ${booking['status']} | Payment: ${booking['payment_status']}'),
                                          trailing: Chip(
                                            label: Text(booking['status'] ?? 'pending'),
                                            backgroundColor: booking['status'] == 'completed' ? Colors.green : Colors.orange,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _infoTile('Name', userData['name'] ?? ''),
                                  _infoTile('Email', userData['email'] ?? ''),
                                  _infoTile('Role', userData['role'] ?? ''),
                                  const SizedBox(height: 20),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      await Supabase.instance.client.auth.signOut();
                                      if (context.mounted) {
                                        Navigator.pushReplacementNamed(context, '/');
                                      }
                                    },
                                    icon: const Icon(Icons.logout),
                                    label: const Text('Logout'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(double.infinity, 50),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(value),
        ],
      ),
    );
  }
}