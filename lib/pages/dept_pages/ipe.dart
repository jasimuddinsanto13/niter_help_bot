import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class IPE extends StatelessWidget {
  const IPE({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("IPE Resources"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Text("IPE Resources Coming Soon", style: TextStyle(fontSize: 18, color: Colors.grey)),
      ),
    );
  }
}
