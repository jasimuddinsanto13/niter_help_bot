import 'package:flutter/material.dart';
import 'package:nccapp/pages/dept_pages/dynamic_resource_page.dart';

class DynamicDeptPage extends StatelessWidget {
  final String department;
  const DynamicDeptPage({super.key, required this.department});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text('$department Resources'),
          centerTitle: true,
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Sem 1'), Tab(text: 'Sem 2'), Tab(text: 'Sem 3'), Tab(text: 'Sem 4'),
              Tab(text: 'Sem 5'), Tab(text: 'Sem 6'), Tab(text: 'Sem 7'), Tab(text: 'Sem 8'),
            ],
          ),
        ),
        body: TabBarView(
          children: List.generate(8, (index) => SemesterContent(department: department, semester: index + 1)),
        ),
      ),
    );
  }
}

class SemesterContent extends StatelessWidget {
  final String department;
  final int semester;
  const SemesterContent({super.key, required this.department, required this.semester});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> categories = [
      {'title': 'Class Notes', 'image': 'assets/images/notes.png'},
      {'title': 'Reference Books', 'image': 'assets/images/books.jpeg'},
      {'title': 'Final Questions', 'image': 'assets/images/questions.jpeg'},
      {'title': 'CT Questions', 'image': 'assets/images/questions.jpeg'},
      {'title': 'Lab Procedures', 'image': 'assets/images/lab.jpeg'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(cat['image']!, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(cat['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("View all $department Sem $semester ${cat['title']}"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DynamicResourceList(
                    department: department,
                    semester: semester,
                    category: cat['title']!,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
