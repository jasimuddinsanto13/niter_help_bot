import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FDAE extends StatelessWidget {
  const FDAE({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FDAE Resources"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Text("FDAE Resources Coming Soon", style: TextStyle(fontSize: 18, color: Colors.grey)),
      ),
    );
  }
}
