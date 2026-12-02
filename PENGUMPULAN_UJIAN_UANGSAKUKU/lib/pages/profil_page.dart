import 'package:flutter/material.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.person_outline,
              size: 64,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(height: 24),
            const Text(
              'Profil Saya',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, thickness: 1, color: Colors.grey),
            const SizedBox(height: 16),
            _buildProfilItem(
              Icons.person,
              'Nama Lengkap',
              'Moch Iksan',
            ),
            _buildProfilItem(
              Icons.class_,
              'Kelas',
              'XII RPL',
            ),
            _buildProfilItem(
              Icons.school,
              'Sekolah',
              'SMK Jakarta Pusat 1',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 24, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}