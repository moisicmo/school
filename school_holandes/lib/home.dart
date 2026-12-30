import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: Column(
          mainAxisAlignment : MainAxisAlignment.center,
          children: [
            Text(
              'APP HOLANDES',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Bienvenido a la aplicación de aprendizaje de holandés. sdsadsadsad sadsad sadsadsad',
              style: TextStyle(fontSize: 16),
            ),
          ],
        )
      ),
    );
  }
}