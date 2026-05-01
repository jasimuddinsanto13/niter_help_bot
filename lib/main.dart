import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nccapp/theme_provider.dart';
import 'package:nccapp/pages/cafe.dart';
import 'package:nccapp/pages/eventmanagement.dart';
import 'package:nccapp/pages/homepage.dart';
import 'package:nccapp/pages/login_page.dart';
import 'package:nccapp/pages/lostfound.dart';
import 'package:nccapp/pages/navigationpage.dart';
import 'package:nccapp/pages/signuppage.dart';
import 'package:nccapp/pages/studyres.dart';

import 'package:nccapp/cart_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NCC App',
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, iconTheme: IconThemeData(color: Colors.black)),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, iconTheme: IconThemeData(color: Colors.white)),
      ),

      initialRoute: '/login',

      routes: {
        '/home': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map<String, dynamic>) {
            return HomePage(
              username: args['username'] ?? "Guest",
              department: args['department'] ?? "Computer Science & Engineering",
            );
          }
          final username = args is String ? args : "Guest";
          return HomePage(username: username);
        },
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignUpPage(),
        '/study_resources': (context) => StudyResourcesPage(),
        '/campus_navigation': (context) => CampusNavigationPage(),
        '/events': (context) => EventPage(),
        '/cafeteria': (context) => CafeteriaPage(),
        '/lost_and_found': (context) => LostAndFoundPage(),
      },
    );
  }
}
