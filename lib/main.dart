import 'package:flutter/material.dart';
import 'package:medical_app/pages/homepage.dart';
import 'pages/intro_page.dart';
import 'pages/login.dart';
import 'pages/signUp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp();

  try {

    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'medicine_channel',
          channelName: 'Medicine Notifications',
          channelDescription: 'Channel for daily medicine reminders',
          defaultColor: Colors.blue,
          importance: NotificationImportance.High,
          channelShowBadge: true,
        ),
      ],
    );
  } catch (e) {
    print("Error initializing Awesome Notifications: $e");
  }


  try {
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  } catch (e) {
    print("Error requesting notification permissions: $e");
  }

  runApp(const MedicineApp());
}

class MedicineApp extends StatelessWidget {
  const MedicineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Medicine App',
      theme: ThemeData.dark(),
      initialRoute: '/',
      routes: {
        '/': (context) => IntroPage(),
        '/login': (context) => Login(),
        '/signup': (context) => SignUpPage(),
        '/homepage': (context) => Homepage(),
      },
    );
  }
}
