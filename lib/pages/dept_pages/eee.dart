import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class EEE extends StatelessWidget {
  const EEE({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("EEE Resources"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Text("EEE Resources Coming Soon", style: TextStyle(fontSize: 18, color: Colors.grey)),
      ),
    );
  }
}
