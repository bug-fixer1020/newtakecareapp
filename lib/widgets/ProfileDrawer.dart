import 'package:flutter/material.dart';
import 'package:takecare/screens/doctors/doctors_page.dart';
import 'package:takecare/screens/medicine/medicine_page.dart';
import 'package:takecare/screens/liveconsult/live_consult_page.dart';
import 'package:takecare/screens/ambulance/ambulance_page.dart';
import 'package:takecare/screens/privatehospitals/private_hospitals_page.dart';
import 'package:takecare/screens/medicalequipment/medical_equipment_page.dart';

class ProfileDrawer extends StatelessWidget {
  final Function(Widget) onItemSelected;

  const ProfileDrawer({super.key, required this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            color: Colors.blue,
            child: const Center(
              child: Text(
                'TakeCare',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildDrawerItem(Icons.local_hospital, 'Doctors', () => onItemSelected(const DoctorsPage())),
                _buildDrawerItem(Icons.medication, 'Medicine', () => onItemSelected(const MedicinePage())),
                _buildDrawerItem(Icons.video_call, 'Live Consult', () => onItemSelected(const LiveConsultPage())),
                _buildDrawerItem(Icons.local_taxi, 'Ambulance', () => onItemSelected(const AmbulancePage())),
                _buildDrawerItem(Icons.business, 'Private Hospitals', () => onItemSelected(const PrivateHospitalsPage())),
                _buildDrawerItem(Icons.medical_services, 'Medical Equipment', () => onItemSelected(const MedicalEquipmentPage())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      onTap: onTap,
    );
  }
}