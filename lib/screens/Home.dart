import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_app/screens/video_playlist_screen.dart';
import 'package:my_app/screens/youtube_service.dart';

import 'bmi_calculator_screen.dart';
import 'consultancy_screen.dart';
import 'map_location_screen.dart';
import 'membership_screen.dart';
import 'about_screen.dart';
import 'signin.dart';
import 'edit_profile_screen.dart';
import 'chatbot_screen.dart'; // Make sure this file exists

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeInAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SignInPage()),
          (route) => false,
    );
  }

  Future<Map<String, dynamic>> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user?.uid).get();
    return doc.data() ?? {};
  }

  Widget buildCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 40),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: FadeTransition(
        opacity: _fadeInAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.asset('assets/images/bkg.png', height: 80)),
            const SizedBox(height: 10),
            const Center(
              child: Text('FitLife App',
                  style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 5),
            const Center(
              child: Text('Your health companion',
                  style: TextStyle(fontSize: 16, color: Colors.white70)),
            ),
            const SizedBox(height: 30),
            buildCard(
              title: 'BMI Calculator',
              subtitle: 'Calculate your Body Mass Index',
              icon: Icons.calculate,
              iconColor: Colors.blue,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const BMICalculatorScreen())),
            ),
            buildCard(
              title: 'Consultancy',
              subtitle: 'Get expert health advice',
              icon: Icons.health_and_safety,
              iconColor: Colors.green,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ConsultancyScreen())),
            ),
            buildCard(
              title: 'Membership',
              subtitle: 'Unlock premium features',
              icon: Icons.card_membership,
              iconColor: Colors.deepPurple,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MembershipScreen())),
            ),
            buildCard(
              title: 'Video Tutorials',
              subtitle: 'Watch health & fitness videos',
              icon: Icons.ondemand_video,
              iconColor: Colors.redAccent,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => VideoPlaylistScreen())),
            ),
            buildCard(
              title: 'Find My Location',
              subtitle: 'Map + Area Name',
              icon: Icons.map,
              iconColor: Colors.teal,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MapScreen())),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      buildMainContent(),
      ChatScreen(), // Make sure to create this screen
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('BMI Calculator App', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.lightBlueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: FutureBuilder<Map<String, dynamic>>(
                future: fetchUserData(),
                builder: (context, snapshot) {
                  final user = FirebaseAuth.instance.currentUser;

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final userData = snapshot.data!;
                  final name = userData['name'] ?? user?.displayName ?? 'No Name';
                  final email = user?.email ?? 'No Email';
                  final photoUrl = userData['photoUrl'];

                  ImageProvider imageProvider;
                  if (photoUrl != null && photoUrl.toString().isNotEmpty) {
                    imageProvider = NetworkImage(photoUrl);
                  } else {
                    imageProvider = const NetworkImage(
                      'https://www.pngitem.com/pimgs/m/146-1468479_my-profile-icon-blank-profile-picture-circle-hd.png',
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.fromLTRB(16, 36, 16, 16),
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 30, backgroundImage: imageProvider),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(email,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 14)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                              );
                              setState(() {});
                            },
                            icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                            label: const Text('Edit',
                                style: TextStyle(color: Colors.white, fontSize: 14)),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About'),
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.health_and_safety),
              title: const Text('Consultancy'),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ConsultancyScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.card_membership),
              title: const Text('Membership'),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => MembershipScreen())),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.3)),
          SafeArea(child: screens[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (value) => setState(() => _selectedIndex = value),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "ChatBot"),
        ],
      ),
    );
  }
}
