import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'adminprofile.dart';
import 'doctorprofile.dart';
import 'userprofile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String userRole = 'user';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getUserRole();
  }

  Future<void> getUserRole() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final response = await Supabase.instance.client
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();
      setState(() {
        userRole = response['role'] ?? 'user';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userRole == 'admin') {
      return const AdminProfilePage();
    } else if (userRole == 'doctor') {
      return const DoctorProfilePage();
    } else {
      return const UserProfilePage();
    }
  }
}