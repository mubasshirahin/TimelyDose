import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:medical_app/pages/progress_page.dart';

import 'package:medical_app/pages/symptoms_page.dart';
import 'package:medical_app/pages/profile_page.dart';
class CustomDrawer extends StatelessWidget {
  final String userName;

  const CustomDrawer({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            // 🔼 User Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: IconButton
                      (icon: Icon(Icons.person),
                      color: Colors.black,
                      onPressed: (){},
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      userName,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),

                ],
              ),
            ),
            Divider(color: Colors.white30),


            _drawerItem(
              icon: 'assets/hamburgerProfile.svg',
              text: 'Profile',
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_)=> const ProfilePage()),
                );
              },
            ),
            _drawerItem(
              icon: 'assets/progress.svg',
              text: 'Progress',
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ProgressPage()),
                );
              },
            ),
            _drawerItem(
              icon: 'assets/symptoms.svg',
              text: 'Symptoms',
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SymptomsPage()),
                );
              },
            ),

            Spacer(),
            Divider(color: Colors.white30),


            _drawerItem(
              icon: 'assets/logOut.svg',
              text: 'Log Out',
              onTap: () {
                Navigator.pushNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required String icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: SvgPicture.asset(icon, color: Color(0xFF53161D), width: 24),
      title: Text(text, style: TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }
}
