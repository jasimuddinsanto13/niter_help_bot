import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:nccapp/CustomShapes/listcard.dart';
import 'package:nccapp/pages/dept_pages/dynamic_dept_page.dart';

class StudyResourcesPage extends StatefulWidget {
  const StudyResourcesPage({super.key});

  @override
  State<StudyResourcesPage> createState() => _StudyResourcesPageState();
}

class _StudyResourcesPageState extends State<StudyResourcesPage> {
  List departments = [];
  bool isLoading = true;
  final String baseUrl = "http://192.168.0.104:8000";

  @override
  void initState() {
    super.initState();
    fetchDepartments();
  }

  Future<void> fetchDepartments() async {
    try {
      // Trying the corrected endpoint first
      final response = await http.get(Uri.parse('$baseUrl/api/study_resources/')).timeout(const Duration(seconds: 5)); 
      
      if (response.statusCode == 200) {
        setState(() {
          departments = json.decode(response.body);
          isLoading = false;
        });
      } else {
        print("API returned ${response.statusCode}, loading defaults.");
        _loadDefaultDepartments();
      }
    } catch (e) {
      print("Error fetching departments: $e");
      _loadDefaultDepartments();
    }
  }

  void _loadDefaultDepartments() {
    setState(() {
      departments = [
        {'name': 'CSE', 'image': 'assets/images/computer.jpg'},
        {'name': 'EEE', 'image': 'assets/images/computer.jpg'},
        {'name': 'TE', 'image': 'assets/images/computer.jpg'},
        {'name': 'IPE', 'image': 'assets/images/computer.jpg'},
        {'name': 'FDAE', 'image': 'assets/images/computer.jpg'},
      ];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Study Resources', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchDepartments,
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: departments.length,
                itemBuilder: (context, index) {
                  final dept = departments[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: listcard(
                      title: dept['name'],
                      subtitle: '(All Semester Resources)',
                      cardImage: (dept['image'] != null && dept['image'].startsWith('http'))
                          ? dept['image']
                          : (dept['image'] != null && !dept['image'].startsWith('assets'))
                              ? "$baseUrl${dept['image']}"
                              : 'assets/images/computer.jpg',
                      onpressed: () {
                        String deptName = dept['name'].toString();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DynamicDeptPage(department: deptName),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
