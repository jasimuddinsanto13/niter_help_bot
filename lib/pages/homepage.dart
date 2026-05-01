import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nccapp/theme_provider.dart';
import 'ProfilePAge.dart';

class HomePage extends StatefulWidget {
  final String username;
  final String department; // ব্যাকএন্ড থেকে আসা ডিপার্টমেন্ট
  const HomePage({Key? key, required this.username, this.department = "Computer Science & Engineering"}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(
            username: widget.username,
            department: widget.department,
          ),
        ),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDarkMode = themeProvider.isDarkMode;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔵 Header Section (Blue Card)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF3F51B5),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              padding: const EdgeInsets.only(left: 30, right: 30, top: 60, bottom: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Picture
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Name
                  Text(widget.username,
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  // 🏢 Dynamic Department from Backend
                  Text(widget.department,
                      style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📚 Academic Section
            _buildSectionTitle("Academics", textColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildMenuCard(context, "Study Resources", Icons.book, Colors.orange, '/study_resources', isDarkMode),
                  _buildAssignmentsCard(context, isDarkMode),
                ],
              ),
            ),

            // 🏫 Campus Life Section
            _buildSectionTitle("Campus Life", textColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildMenuCard(context, "Events", Icons.event, Colors.purple, '/events', isDarkMode),
                  _buildMenuCard(context, "Cafeteria", Icons.fastfood, Colors.redAccent, '/cafeteria', isDarkMode),
                ],
              ),
            ),

            // 🛠️ Services Section
            _buildSectionTitle("Services", textColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildMenuCard(context, "Navigation", Icons.map, Colors.green, '/campus_navigation', isDarkMode),
                  _buildMenuCard(context, "Lost & Found", Icons.search, Colors.teal, '/lost_and_found', isDarkMode),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF3F51B5),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildAssignmentsCard(BuildContext context, bool isDarkMode) {
    // এখানে আপনি পরে ব্যাকএন্ড থেকে আসা অ্যাসাইনমেন্টের লিস্ট চেক করতে পারেন
    List<String> assignments = []; // যদি অ্যাসাইনমেন্ট থাকে তবে এই লিস্টে থাকবে

    return Expanded(
      child: GestureDetector(
        onTap: () {
          _showAssignmentStatus(context, assignments, isDarkMode);
        },
        child: Container(
          height: 110,
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.assignment, color: Colors.blue, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                "Assignments",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAssignmentStatus(BuildContext context, List<String> assignments, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 25),
              Icon(
                assignments.isEmpty ? Icons.check_circle_outline : Icons.pending_actions,
                size: 60,
                color: assignments.isEmpty ? Colors.green : Colors.orange,
              ),
              const SizedBox(height: 20),
              Text(
                assignments.isEmpty ? "All Caught Up!" : "Action Required",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                assignments.isEmpty ? "No assignment have to do." : "Assignment have to done soon.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3F51B5),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Close", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, String? route, bool isDarkMode) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (route != null) Navigator.pushNamed(context, route);
        },
        child: Container(
          height: 110,
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 10),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDarkMode ? Colors.white : Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }
}
