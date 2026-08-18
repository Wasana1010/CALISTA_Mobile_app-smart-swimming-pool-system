import 'package:flutter/material.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0077BE),
        elevation: 0,
        title: const Text("Contact Us", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.pool, size: 50, color: Color(0xFF0077BE)),
            ),
            const SizedBox(height: 20),
            const Text(
              "CALISTA",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0077BE),
              ),
            ),
            const Text(
              "Swimming Pool Monitoring System",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Contact Cards
            _buildContactCard(
              Icons.location_on,
              "Address",
              "No 721/2, Main Street,\nGalle, Sri Lanka",
              Colors.red,
            ),
            const SizedBox(height: 15),

            _buildContactCard(
              Icons.phone,
              "Phone",
              "+94 77 123 4567",
              Colors.green,
            ),
            const SizedBox(height: 15),

            _buildContactCard(
              Icons.email,
              "Email",
              "calistapool@gmail.com",
              Colors.blue,
            ),
            const SizedBox(height: 15),

            _buildContactCard(
              Icons.access_time,
              "Working Hours",
              "Monday - Friday: 8:00 AM - 6:00 PM\nSaturday: 9:00 AM - 2:00 PM\nSunday: Closed",
              Colors.orange,
            ),

            const SizedBox(height: 30),

            // Social Media
            const Text(
              "Follow Us",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialIcon(Icons.facebook, Colors.blue),
                const SizedBox(width: 20),
                _buildSocialIcon(Icons.camera_alt, Colors.purple),
                const SizedBox(width: 20),
                _buildSocialIcon(Icons.message, Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(
      IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, Color color) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color),
    );
  }
}
