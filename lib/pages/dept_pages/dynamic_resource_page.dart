import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:nccapp/pages/dept_pages/pdfview.dart';
import 'package:url_launcher/url_launcher.dart';

class DynamicResourceList extends StatefulWidget {
  final String department;
  final int semester;
  final String category;

  const DynamicResourceList({
    super.key,
    required this.department,
    required this.semester,
    required this.category,
  });

  @override
  State<DynamicResourceList> createState() => _DynamicResourceListState();
}

class _DynamicResourceListState extends State<DynamicResourceList> {
  List resources = [];
  bool isLoading = true;
  final String baseUrl = "http://192.168.0.104:8000";

  @override
  void initState() {
    super.initState();
    fetchResources();
  }

  Future<void> fetchResources() async {
    try {
      final response = await http.get(Uri.parse(
          '$baseUrl/api/study_resources/items/?department=${widget.department}&semester=${widget.semester}&category=${widget.category}'));
      
      if (response.statusCode == 200) {
        setState(() {
          resources = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching resources: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : resources.isEmpty
              ? const Center(child: Text("No items added yet by Admin."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: resources.length,
                  itemBuilder: (context, index) {
                    final item = resources[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text(item['title'] ?? item['name'] ?? "Resource Item"),
                        subtitle: Text(item['description'] ?? "Click to view/download"),
                        trailing: const Icon(Icons.download),
                        onTap: () {
                          String fileUrl = item['file'] ?? item['url'] ?? "";
                          if (!fileUrl.startsWith('http')) {
                            fileUrl = "$baseUrl$fileUrl";
                          }
                          
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PDFViewerPage(
                                assetPath: '', // We use downloadUrl for network files
                                downloadUrl: fileUrl,
                                fileName: item['title'] ?? 'document.pdf',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
