import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  int selectedIndex = 0;
  
  final List<Map<String, dynamic>> menuItems = [
    {'title': 'Users', 'icon': Icons.people},
    {'title': 'Doctors', 'icon': Icons.local_hospital},
    {'title': 'Live Consult', 'icon': Icons.video_call},
    {'title': 'Ambulance', 'icon': Icons.local_taxi},
    {'title': 'Hospitals', 'icon': Icons.business},
    {'title': 'Equipment', 'icon': Icons.medical_services},
    {'title': 'Bookings', 'icon': Icons.bookmark},
    {'title': 'Logout', 'icon': Icons.logout},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        elevation: 1,
      ),
      body: Center(
        child: SizedBox(
          width: 430,
          height: 932,
          child: Row(
            children: [
              // Left Side Menu - Only Icons
              Container(
                width: 70,
                color: Colors.blue.shade50,
                child: ListView.builder(
                  itemCount: menuItems.length,
                  itemBuilder: (context, index) {
                    final isSelected = selectedIndex == index;
                    final isLogout = menuItems[index]['title'] == 'Logout';
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Icon(
                          menuItems[index]['icon'] as IconData,
                          color: isSelected ? Colors.white : (isLogout ? Colors.red : Colors.blue),
                          size: 28,
                        ),
                        onPressed: () {
                          if (isLogout) {
                            _showLogoutDialog(context);
                          } else {
                            setState(() => selectedIndex = index);
                          }
                        },
                        tooltip: menuItems[index]['title'],
                      ),
                    );
                  },
                ),
              ),
              // Right Side Content
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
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

  Widget _buildContent() {
    switch (selectedIndex) {
      case 0: return const UsersManagement();
      case 1: return const DoctorsManagement();
      case 2: return const LiveConsultManagement();
      case 3: return const AmbulanceManagement();
      case 4: return const HospitalsManagement();
      case 5: return const EquipmentManagement();
      case 6: return const AllBookingsView();
      default: return const Center(child: Text('Select an option'));
    }
  }
}

// Users Management
class UsersManagement extends StatefulWidget {
  const UsersManagement({super.key});

  @override
  State<UsersManagement> createState() => _UsersManagementState();
}

class _UsersManagementState extends State<UsersManagement> {
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('users').select();
    setState(() {
      users = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> updateUserRole(String userId, String newRole) async {
    await Supabase.instance.client.from('users').update({'role': newRole}).eq('id', userId);
    fetchUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User role updated to $newRole'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> deleteUser(String userId) async {
    await Supabase.instance.client.from('users').delete().eq('id', userId);
    fetchUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = users.where((u) =>
        u['name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        u['email'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by name or email',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true,
            ),
            onChanged: (value) => setState(() => searchQuery = value),
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.blue,
                                  child: Icon(Icons.person, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      Text(user['email'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: user['role'] == 'admin' ? Colors.red.shade50 : Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    user['role'],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: user['role'] == 'admin' ? Colors.red : Colors.blue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (user['role'] != 'admin')
                                  ElevatedButton(
                                    onPressed: () => updateUserRole(user['id'], 'admin'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(70, 28),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      textStyle: const TextStyle(fontSize: 10),
                                    ),
                                    child: const Text('Make Admin'),
                                  ),
                                if (user['role'] != 'doctor')
                                  ElevatedButton(
                                    onPressed: () => updateUserRole(user['id'], 'doctor'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(70, 28),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      textStyle: const TextStyle(fontSize: 10),
                                    ),
                                    child: const Text('Make Doctor'),
                                  ),
                                if (user['role'] != 'user')
                                  ElevatedButton(
                                    onPressed: () => updateUserRole(user['id'], 'user'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(70, 28),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      textStyle: const TextStyle(fontSize: 10),
                                    ),
                                    child: const Text('Make User'),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  onPressed: () => deleteUser(user['id']),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// Doctors Management
class DoctorsManagement extends StatefulWidget {
  const DoctorsManagement({super.key});

  @override
  State<DoctorsManagement> createState() => _DoctorsManagementState();
}

class _DoctorsManagementState extends State<DoctorsManagement> {
  List<Map<String, dynamic>> doctors = [];
  bool isLoading = true;
  bool showAddForm = false;
  String searchQuery = '';
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _imageController = TextEditingController();
  final _feesController = TextEditingController();
  final _experienceController = TextEditingController();
  final _educationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _availabilityController = TextEditingController();
  final _aboutController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('doctors').select();
    setState(() {
      doctors = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> addDoctor() async {
    if (_formKey.currentState!.validate()) {
      await Supabase.instance.client.from('doctors').insert({
        'name': _nameController.text,
        'specialty': _specialtyController.text,
        'image': _imageController.text,
        'fees': int.parse(_feesController.text),
        'experience': _experienceController.text,
        'education': _educationController.text,
        'hospital': _hospitalController.text,
        'availability': _availabilityController.text,
        'about': _aboutController.text,
        'rating': 4.5,
        'reviews': 0,
      });
      fetchDoctors();
      setState(() => showAddForm = false);
      _clearControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor added'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> updateDoctor(String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('doctors').update(data).eq('id', id);
    fetchDoctors();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor updated'), backgroundColor: Colors.blue),
    );
  }

  Future<void> deleteDoctor(String id) async {
    await Supabase.instance.client.from('doctors').delete().eq('id', id);
    fetchDoctors();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor deleted'), backgroundColor: Colors.red),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _specialtyController.clear();
    _imageController.clear();
    _feesController.clear();
    _experienceController.clear();
    _educationController.clear();
    _hospitalController.clear();
    _availabilityController.clear();
    _aboutController.clear();
  }

  void _showEditDialog(Map<String, dynamic> doctor) {
    final nameController = TextEditingController(text: doctor['name']);
    final specialtyController = TextEditingController(text: doctor['specialty']);
    final feesController = TextEditingController(text: doctor['fees'].toString());
    final imageController = TextEditingController(text: doctor['image']);
    final experienceController = TextEditingController(text: doctor['experience']);
    final educationController = TextEditingController(text: doctor['education']);
    final hospitalController = TextEditingController(text: doctor['hospital']);
    final availabilityController = TextEditingController(text: doctor['availability']);
    final aboutController = TextEditingController(text: doctor['about']);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Doctor'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: specialtyController, decoration: const InputDecoration(labelText: 'Specialty', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: feesController, decoration: const InputDecoration(labelText: 'Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: experienceController, decoration: const InputDecoration(labelText: 'Experience', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: educationController, decoration: const InputDecoration(labelText: 'Education', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: hospitalController, decoration: const InputDecoration(labelText: 'Hospital', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: availabilityController, decoration: const InputDecoration(labelText: 'Availability', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: aboutController, decoration: const InputDecoration(labelText: 'About', border: OutlineInputBorder()), maxLines: 2),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              updateDoctor(doctor['id'], {
                'name': nameController.text,
                'specialty': specialtyController.text,
                'fees': int.parse(feesController.text),
                'image': imageController.text,
                'experience': experienceController.text,
                'education': educationController.text,
                'hospital': hospitalController.text,
                'availability': availabilityController.text,
                'about': aboutController.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = doctors.where((d) =>
        d['name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        d['specialty'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search doctors...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => showAddForm = !showAddForm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(10),
                  minimumSize: const Size(40, 40),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
        if (showAddForm)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _specialtyController, decoration: const InputDecoration(labelText: 'Specialty', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _feesController, decoration: const InputDecoration(labelText: 'Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 6),
                    TextField(controller: _experienceController, decoration: const InputDecoration(labelText: 'Experience', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _educationController, decoration: const InputDecoration(labelText: 'Education', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _hospitalController, decoration: const InputDecoration(labelText: 'Hospital', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _availabilityController, decoration: const InputDecoration(labelText: 'Availability', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _aboutController, decoration: const InputDecoration(labelText: 'About', border: OutlineInputBorder()), maxLines: 2),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: addDoctor,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text('Add Doctor'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredDoctors.length,
                  itemBuilder: (context, index) {
                    final doctor = filteredDoctors[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.network(
                                doctor['image'] ?? '',
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 45,
                                    height: 45,
                                    color: Colors.blue.shade100,
                                    child: const Icon(Icons.person, size: 25, color: Colors.blue),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(doctor['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(doctor['specialty'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  Text('\$${doctor['fees']}', style: const TextStyle(fontSize: 11, color: Colors.green)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditDialog(doctor),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteDoctor(doctor['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// Live Consult Management
class LiveConsultManagement extends StatefulWidget {
  const LiveConsultManagement({super.key});

  @override
  State<LiveConsultManagement> createState() => _LiveConsultManagementState();
}

class _LiveConsultManagementState extends State<LiveConsultManagement> {
  List<Map<String, dynamic>> doctors = [];
  bool isLoading = true;
  String searchQuery = '';
  bool showAddForm = false;
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _imageController = TextEditingController();
  final _feesController = TextEditingController();
  final _experienceController = TextEditingController();
  final _educationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _aboutController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('liveconsult').select();
    setState(() {
      doctors = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> addDoctor() async {
    if (_formKey.currentState!.validate()) {
      await Supabase.instance.client.from('liveconsult').insert({
        'name': _nameController.text,
        'specialty': _specialtyController.text,
        'image': _imageController.text,
        'fees': int.parse(_feesController.text),
        'experience': _experienceController.text,
        'education': _educationController.text,
        'hospital': _hospitalController.text,
        'about': _aboutController.text,
        'rating': 4.5,
        'reviews': 0,
        'is_online': true,
        'consultation_type': 'video',
      });
      fetchDoctors();
      setState(() => showAddForm = false);
      _clearControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live consult doctor added'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> updateDoctor(String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('liveconsult').update(data).eq('id', id);
    fetchDoctors();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor updated'), backgroundColor: Colors.blue),
    );
  }

  Future<void> deleteDoctor(String id) async {
    await Supabase.instance.client.from('liveconsult').delete().eq('id', id);
    fetchDoctors();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doctor deleted'), backgroundColor: Colors.red),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _specialtyController.clear();
    _imageController.clear();
    _feesController.clear();
    _experienceController.clear();
    _educationController.clear();
    _hospitalController.clear();
    _aboutController.clear();
  }

  void _showEditDialog(Map<String, dynamic> doctor) {
    final nameController = TextEditingController(text: doctor['name']);
    final specialtyController = TextEditingController(text: doctor['specialty']);
    final feesController = TextEditingController(text: doctor['fees'].toString());
    final imageController = TextEditingController(text: doctor['image']);
    final experienceController = TextEditingController(text: doctor['experience']);
    final educationController = TextEditingController(text: doctor['education']);
    final hospitalController = TextEditingController(text: doctor['hospital']);
    final aboutController = TextEditingController(text: doctor['about']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Live Consult Doctor'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: specialtyController, decoration: const InputDecoration(labelText: 'Specialty', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: feesController, decoration: const InputDecoration(labelText: 'Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: experienceController, decoration: const InputDecoration(labelText: 'Experience', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: educationController, decoration: const InputDecoration(labelText: 'Education', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: hospitalController, decoration: const InputDecoration(labelText: 'Hospital', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: aboutController, decoration: const InputDecoration(labelText: 'About', border: OutlineInputBorder()), maxLines: 2),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              updateDoctor(doctor['id'], {
                'name': nameController.text,
                'specialty': specialtyController.text,
                'fees': int.parse(feesController.text),
                'image': imageController.text,
                'experience': experienceController.text,
                'education': educationController.text,
                'hospital': hospitalController.text,
                'about': aboutController.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDoctors = doctors.where((d) =>
        d['name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        d['specialty'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search live consult...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => showAddForm = !showAddForm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(10),
                  minimumSize: const Size(40, 40),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
        if (showAddForm)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _specialtyController, decoration: const InputDecoration(labelText: 'Specialty', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _feesController, decoration: const InputDecoration(labelText: 'Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 6),
                    TextField(controller: _experienceController, decoration: const InputDecoration(labelText: 'Experience', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _educationController, decoration: const InputDecoration(labelText: 'Education', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _hospitalController, decoration: const InputDecoration(labelText: 'Hospital', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _aboutController, decoration: const InputDecoration(labelText: 'About', border: OutlineInputBorder()), maxLines: 2),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: addDoctor,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Add Live Consult Doctor'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredDoctors.length,
                  itemBuilder: (context, index) {
                    final doctor = filteredDoctors[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.network(
                                doctor['image'] ?? '',
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 45,
                                    height: 45,
                                    color: Colors.green.shade100,
                                    child: const Icon(Icons.person, size: 25, color: Colors.green),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(doctor['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(doctor['specialty'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  Text('\$${doctor['fees']}', style: const TextStyle(fontSize: 11, color: Colors.green)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditDialog(doctor),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteDoctor(doctor['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// Ambulance Management
class AmbulanceManagement extends StatefulWidget {
  const AmbulanceManagement({super.key});

  @override
  State<AmbulanceManagement> createState() => _AmbulanceManagementState();
}

class _AmbulanceManagementState extends State<AmbulanceManagement> {
  List<Map<String, dynamic>> ambulances = [];
  bool isLoading = true;
  String searchQuery = '';
  bool showAddForm = false;
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _imageController = TextEditingController();
  final _baseFeeController = TextEditingController();
  final _perKmFeeController = TextEditingController();
  final _vehicleTypeController = TextEditingController();
  final _contactController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAmbulances();
  }

  Future<void> fetchAmbulances() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('ambulance').select();
    setState(() {
      ambulances = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> addAmbulance() async {
    if (_formKey.currentState!.validate()) {
      await Supabase.instance.client.from('ambulance').insert({
        'provider_name': _nameController.text,
        'service_type': _typeController.text,
        'image': _imageController.text,
        'base_fee': int.parse(_baseFeeController.text),
        'per_km_fee': int.parse(_perKmFeeController.text),
        'vehicle_type': _vehicleTypeController.text,
        'contact_number': _contactController.text,
        'rating': 4.5,
        'reviews': 0,
        'is_available': true,
        'response_time': '10-15 minutes',
        'coverage_area': 'City Area',
        'about': 'Ambulance service provider',
      });
      fetchAmbulances();
      setState(() => showAddForm = false);
      _clearControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ambulance added'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> updateAmbulance(String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('ambulance').update(data).eq('id', id);
    fetchAmbulances();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ambulance updated'), backgroundColor: Colors.blue),
    );
  }

  Future<void> deleteAmbulance(String id) async {
    await Supabase.instance.client.from('ambulance').delete().eq('id', id);
    fetchAmbulances();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ambulance deleted'), backgroundColor: Colors.red),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _typeController.clear();
    _imageController.clear();
    _baseFeeController.clear();
    _perKmFeeController.clear();
    _vehicleTypeController.clear();
    _contactController.clear();
  }

  void _showEditDialog(Map<String, dynamic> ambulance) {
    final nameController = TextEditingController(text: ambulance['provider_name']);
    final typeController = TextEditingController(text: ambulance['service_type']);
    final baseFeeController = TextEditingController(text: ambulance['base_fee'].toString());
    final perKmFeeController = TextEditingController(text: ambulance['per_km_fee'].toString());
    final vehicleController = TextEditingController(text: ambulance['vehicle_type']);
    final contactController = TextEditingController(text: ambulance['contact_number']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Ambulance'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Provider Name', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: typeController, decoration: const InputDecoration(labelText: 'Service Type', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: baseFeeController, decoration: const InputDecoration(labelText: 'Base Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: perKmFeeController, decoration: const InputDecoration(labelText: 'Per KM Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: vehicleController, decoration: const InputDecoration(labelText: 'Vehicle Type', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder())),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              updateAmbulance(ambulance['id'], {
                'provider_name': nameController.text,
                'service_type': typeController.text,
                'base_fee': int.parse(baseFeeController.text),
                'per_km_fee': int.parse(perKmFeeController.text),
                'vehicle_type': vehicleController.text,
                'contact_number': contactController.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAmbulances = ambulances.where((a) =>
        a['provider_name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        a['service_type'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search ambulances...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => showAddForm = !showAddForm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(10),
                  minimumSize: const Size(40, 40),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
        if (showAddForm)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Provider Name', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _typeController, decoration: const InputDecoration(labelText: 'Service Type', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _baseFeeController, decoration: const InputDecoration(labelText: 'Base Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 6),
                    TextField(controller: _perKmFeeController, decoration: const InputDecoration(labelText: 'Per KM Fee', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 6),
                    TextField(controller: _vehicleTypeController, decoration: const InputDecoration(labelText: 'Vehicle Type', border: OutlineInputBorder())),
                    const SizedBox(height: 6),
                    TextField(controller: _contactController, decoration: const InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: addAmbulance,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Add Ambulance'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredAmbulances.length,
                  itemBuilder: (context, index) {
                    final ambulance = filteredAmbulances[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                ambulance['image'] ?? '',
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 45,
                                    height: 45,
                                    color: Colors.red.shade100,
                                    child: const Icon(Icons.local_taxi, size: 25, color: Colors.red),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ambulance['provider_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(ambulance['service_type'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  Text('Base: \$${ambulance['base_fee']} + \$${ambulance['per_km_fee']}/km', style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditDialog(ambulance),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteAmbulance(ambulance['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// Hospitals Management (with Edit)
class HospitalsManagement extends StatefulWidget {
  const HospitalsManagement({super.key});

  @override
  State<HospitalsManagement> createState() => _HospitalsManagementState();
}

class _HospitalsManagementState extends State<HospitalsManagement> {
  List<Map<String, dynamic>> hospitals = [];
  bool isLoading = true;
  String searchQuery = '';
  bool showAddForm = false;
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _imageController = TextEditingController();
  final _bedsController = TextEditingController();
  final _contactController = TextEditingController();
  final _cityController = TextEditingController(text: 'Sylhet');

  @override
  void initState() {
    super.initState();
    fetchHospitals();
  }

  Future<void> fetchHospitals() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('private_hospitals').select();
    setState(() {
      hospitals = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> addHospital() async {
    if (_formKey.currentState!.validate()) {
      await Supabase.instance.client.from('private_hospitals').insert({
        'hospital_name': _nameController.text,
        'location': _locationController.text,
        'city': _cityController.text,
        'image': _imageController.text,
        'bed_count': int.parse(_bedsController.text),
        'contact_number': _contactController.text,
        'rating': 4.5,
        'reviews': 0,
        'established': '2020',
        'doctors_count': 50,
        'is_available': true,
      });
      fetchHospitals();
      setState(() => showAddForm = false);
      _clearControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hospital added'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> updateHospital(String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('private_hospitals').update(data).eq('id', id);
    fetchHospitals();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hospital updated'), backgroundColor: Colors.blue),
    );
  }

  Future<void> deleteHospital(String id) async {
    await Supabase.instance.client.from('private_hospitals').delete().eq('id', id);
    fetchHospitals();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hospital deleted'), backgroundColor: Colors.red),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _locationController.clear();
    _imageController.clear();
    _bedsController.clear();
    _contactController.clear();
  }

  void _showEditDialog(Map<String, dynamic> hospital) {
    final nameController = TextEditingController(text: hospital['hospital_name']);
    final locationController = TextEditingController(text: hospital['location']);
    final bedsController = TextEditingController(text: hospital['bed_count'].toString());
    final contactController = TextEditingController(text: hospital['contact_number']);
    final imageController = TextEditingController(text: hospital['image']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Hospital'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Hospital Name', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Location', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: bedsController, decoration: const InputDecoration(labelText: 'Number of Beds', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: contactController, decoration: const InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              updateHospital(hospital['id'], {
                'hospital_name': nameController.text,
                'location': locationController.text,
                'bed_count': int.parse(bedsController.text),
                'contact_number': contactController.text,
                'image': imageController.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredHospitals = hospitals.where((h) =>
        h['hospital_name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        h['location'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search hospitals...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => showAddForm = !showAddForm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(10),
                  minimumSize: const Size(40, 40),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
        if (showAddForm)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.teal),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Hospital Name', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _locationController, decoration: const InputDecoration(labelText: 'Location', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _bedsController, decoration: const InputDecoration(labelText: 'Number of Beds', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  const SizedBox(height: 6),
                  TextField(controller: _contactController, decoration: const InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: addHospital,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                    child: const Text('Add Hospital'),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredHospitals.length,
                  itemBuilder: (context, index) {
                    final hospital = filteredHospitals[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                hospital['image'] ?? '',
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 45,
                                    height: 45,
                                    color: Colors.teal.shade100,
                                    child: const Icon(Icons.local_hospital, size: 25, color: Colors.teal),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(hospital['hospital_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text('${hospital['location']}, ${hospital['city']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  Text('${hospital['bed_count']} beds', style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditDialog(hospital),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteHospital(hospital['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// Equipment Management (with Edit)
class EquipmentManagement extends StatefulWidget {
  const EquipmentManagement({super.key});

  @override
  State<EquipmentManagement> createState() => _EquipmentManagementState();
}

class _EquipmentManagementState extends State<EquipmentManagement> {
  List<Map<String, dynamic>> equipment = [];
  bool isLoading = true;
  String searchQuery = '';
  bool showAddForm = false;
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchEquipment();
  }

  Future<void> fetchEquipment() async {
    setState(() => isLoading = true);
    final response = await Supabase.instance.client.from('medical_equipment').select();
    setState(() {
      equipment = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> addEquipment() async {
    if (_formKey.currentState!.validate()) {
      await Supabase.instance.client.from('medical_equipment').insert({
        'equipment_name': _nameController.text,
        'category': _categoryController.text,
        'image': _imageController.text,
        'price': double.parse(_priceController.text),
        'stock_quantity': int.parse(_stockController.text),
        'rating': 4.5,
        'reviews': 0,
        'is_available': true,
        'for_whom': 'General Users',
        'brand': 'Standard',
        'warranty': '1 Year',
      });
      fetchEquipment();
      setState(() => showAddForm = false);
      _clearControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Equipment added'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> updateEquipment(String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from('medical_equipment').update(data).eq('id', id);
    fetchEquipment();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Equipment updated'), backgroundColor: Colors.blue),
    );
  }

  Future<void> deleteEquipment(String id) async {
    await Supabase.instance.client.from('medical_equipment').delete().eq('id', id);
    fetchEquipment();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Equipment deleted'), backgroundColor: Colors.red),
    );
  }

  void _clearControllers() {
    _nameController.clear();
    _categoryController.clear();
    _imageController.clear();
    _priceController.clear();
    _stockController.clear();
  }

  void _showEditDialog(Map<String, dynamic> item) {
    final nameController = TextEditingController(text: item['equipment_name']);
    final categoryController = TextEditingController(text: item['category']);
    final priceController = TextEditingController(text: item['price'].toString());
    final stockController = TextEditingController(text: item['stock_quantity'].toString());
    final imageController = TextEditingController(text: item['image']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Equipment'),
        content: SizedBox(
          width: 350,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Equipment Name', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: categoryController, decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder())),
                const SizedBox(height: 6),
                TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: stockController, decoration: const InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 6),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              updateEquipment(item['id'], {
                'equipment_name': nameController.text,
                'category': categoryController.text,
                'price': double.parse(priceController.text),
                'stock_quantity': int.parse(stockController.text),
                'image': imageController.text,
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredEquipment = equipment.where((e) =>
        e['equipment_name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
        e['category'].toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search equipment...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => showAddForm = !showAddForm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(10),
                  minimumSize: const Size(40, 40),
                ),
                child: const Icon(Icons.add, size: 20),
              ),
            ],
          ),
        ),
        if (showAddForm)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Equipment Name', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  const SizedBox(height: 6),
                  TextField(controller: _stockController, decoration: const InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: addEquipment,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text('Add Equipment'),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: filteredEquipment.length,
                  itemBuilder: (context, index) {
                    final item = filteredEquipment[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item['image'] ?? '',
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 45,
                                    height: 45,
                                    color: Colors.blue.shade100,
                                    child: const Icon(Icons.medical_services, size: 25, color: Colors.blue),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['equipment_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(item['category'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  Text('\$${item['price']}', style: const TextStyle(fontSize: 11, color: Colors.green)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                              onPressed: () => _showEditDialog(item),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                              onPressed: () => deleteEquipment(item['id']),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// All Bookings View
class AllBookingsView extends StatefulWidget {
  const AllBookingsView({super.key});

  @override
  State<AllBookingsView> createState() => _AllBookingsViewState();
}

class _AllBookingsViewState extends State<AllBookingsView> {
  List<Map<String, dynamic>> allBookings = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadAllBookings();
  }

  Future<void> loadAllBookings() async {
    setState(() => isLoading = true);
    
    final doctorB = await Supabase.instance.client.from('doctor_bookings').select();
    final ambulanceB = await Supabase.instance.client.from('ambulance_bookings').select();
    final hospitalB = await Supabase.instance.client.from('hospital_bookings').select();
    final equipmentB = await Supabase.instance.client.from('equipment_bookings').select();
    final medicineB = await Supabase.instance.client.from('medicine_bookings').select();
    final liveB = await Supabase.instance.client.from('liveconsult_bookings').select();
    
    setState(() {
      allBookings = [
        ...?doctorB, ...?ambulanceB, ...?hospitalB, 
        ...?equipmentB, ...?medicineB, ...?liveB
      ].map((e) => e as Map<String, dynamic>).toList();
      isLoading = false;
    });
  }

  Future<void> updateBookingStatus(String id, String table, String status) async {
    await Supabase.instance.client.from(table).update({'status': status}).eq('id', id);
    loadAllBookings();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status updated to $status'), backgroundColor: Colors.green),
    );
  }

  String getBookingType(Map<String, dynamic> booking) {
    if (booking.containsKey('doctor_name')) return 'Doctor';
    if (booking.containsKey('provider_name')) return 'Ambulance';
    if (booking.containsKey('hospital_name')) return 'Hospital';
    if (booking.containsKey('equipment_name')) return 'Equipment';
    if (booking.containsKey('medicine_name')) return 'Medicine';
    return 'Live Consult';
  }

  String getBookingTable(Map<String, dynamic> booking) {
    if (booking.containsKey('doctor_name')) return 'doctor_bookings';
    if (booking.containsKey('provider_name')) return 'ambulance_bookings';
    if (booking.containsKey('hospital_name')) return 'hospital_bookings';
    if (booking.containsKey('equipment_name')) return 'equipment_bookings';
    if (booking.containsKey('medicine_name')) return 'medicine_bookings';
    return 'liveconsult_bookings';
  }

  @override
  Widget build(BuildContext context) {
    final filteredBookings = allBookings.where((b) =>
        (b['user_name'] ?? '').toLowerCase().contains(searchQuery.toLowerCase()) ||
        (b['doctor_name'] ?? b['provider_name'] ?? b['hospital_name'] ?? '').toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by user or service name...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true,
            ),
            onChanged: (value) => setState(() => searchQuery = value),
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : filteredBookings.isEmpty
                  ? const Center(child: Text('No bookings found'))
                  : ListView.builder(
                      itemCount: filteredBookings.length,
                      itemBuilder: (context, index) {
                        final booking = filteredBookings[index];
                        final type = getBookingType(booking);
                        final table = getBookingTable(booking);
                        
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: type == 'Doctor' ? Colors.blue.shade50 : 
                                               type == 'Ambulance' ? Colors.red.shade50 :
                                               type == 'Hospital' ? Colors.teal.shade50 : Colors.purple.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(type, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                    const Spacer(),
                                    DropdownButton<String>(
                                      value: booking['status'],
                                      items: const [
                                        DropdownMenuItem(value: 'pending', child: Text('Pending', style: TextStyle(fontSize: 12))),
                                        DropdownMenuItem(value: 'completed', child: Text('Completed', style: TextStyle(fontSize: 12))),
                                        DropdownMenuItem(value: 'cancelled', child: Text('Cancelled', style: TextStyle(fontSize: 12))),
                                      ],
                                      onChanged: (newStatus) {
                                        if (newStatus != null) {
                                          updateBookingStatus(booking['id'], table, newStatus);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text('User: ${booking['user_name']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('Service: ${booking['doctor_name'] ?? booking['provider_name'] ?? booking['hospital_name'] ?? booking['equipment_name'] ?? 'N/A'}', style: const TextStyle(fontSize: 11)),
                                if (booking['total_fee'] != null)
                                  Text('Amount: \$${booking['total_fee']}', style: const TextStyle(fontSize: 11, color: Colors.green)),
                                if (booking['transaction_id'] != null)
                                  Text('Txn: ${booking['transaction_id']}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}