import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:nccapp/theme_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProfilePage extends StatefulWidget {
  final String username;
  final String department;
  const ProfilePage({Key? key, required this.username, required this.department}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final String baseUrl = "http://192.168.0.104:8000";
  final storage = const FlutterSecureStorage();
  final ImagePicker _picker = ImagePicker();
  
  late TextEditingController nameController;
  late TextEditingController departmentController;
  
  String? profileImageUrl;
  XFile? _newProfileImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.username);
    departmentController = TextEditingController(text: widget.department);
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      String? token = await storage.read(key: 'access_token');
      final response = await http.get(
        Uri.parse('$baseUrl/api/accounts/profile/'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          departmentController.text = data['department'] ?? widget.department;
          if (data['image'] != null) {
            profileImageUrl = data['image'].startsWith('http') 
                ? data['image'] 
                : "$baseUrl${data['image']}";
          }
        });
      }
    } catch (e) {
      print("Error fetching profile: $e");
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      String? token = await storage.read(key: 'access_token');
      var request = http.MultipartRequest('PATCH', Uri.parse('$baseUrl/api/accounts/profile/'));
      request.headers['Authorization'] = 'Bearer $token';
      
      request.fields['department'] = departmentController.text;

      if (_newProfileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _newProfileImage!.path));
      }

      var streamedResponse = await request.send();
      if (streamedResponse.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
        _fetchProfile();
        setState(() => _newProfileImage = null);
      }
    } catch (e) {
      print("Error saving profile: $e");
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showEditForm(bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Edit Profile", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setModalState(() => _newProfileImage = image);
                      setState(() {});
                    }
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _newProfileImage != null 
                        ? FileImage(File(_newProfileImage!.path)) 
                        : (profileImageUrl != null ? NetworkImage(profileImageUrl!) : null) as ImageProvider?,
                    child: _newProfileImage == null && profileImageUrl == null 
                        ? const Icon(Icons.camera_alt, size: 30, color: Colors.grey) 
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                _buildPopupTextField(Icons.school, "Department", departmentController, isDarkMode),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: _isSaving ? null : () async {
                      await _saveProfile();
                      Navigator.pop(context);
                    },
                    child: _isSaving 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text("Save Changes", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPopupTextField(IconData icon, String label, TextEditingController controller, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.blue),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDarkMode = themeProvider.isDarkMode;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: textColor), onPressed: () => Navigator.pop(context)),
        title: Text("Profile", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 55, 
                    backgroundColor: Colors.blue, 
                    child: CircleAvatar(
                      radius: 52, 
                      backgroundImage: profileImageUrl != null 
                          ? NetworkImage(profileImageUrl!) 
                          : const NetworkImage('https://cdn-icons-png.flaticon.com/512/149/149071.png'),
                    )
                  ),
                  const SizedBox(height: 15),
                  Text(widget.username, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                  Text(departmentController.text, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _showEditForm(isDarkMode),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue)),
                      child: const Text("Edit Profile", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildSection(
              title: "Academic Information",
              isDarkMode: isDarkMode,
              items: [
                _buildInfoTile(Icons.school, "Department", departmentController.text, isDarkMode),
                _buildInfoTile(Icons.badge, "User ID", widget.username, isDarkMode),
              ],
            ),
            _buildSection(
              title: "Settings",
              isDarkMode: isDarkMode,
              items: [
                ListTile(
                  leading: const Icon(Icons.palette, color: Colors.blue),
                  title: Text("Dark Mode", style: TextStyle(color: textColor)),
                  trailing: Switch(
                    value: isDarkMode,
                    onChanged: (val) => themeProvider.toggleTheme(),
                  ),
                ),
              ],
            ),
            _buildSection(
              title: "Account",
              isDarkMode: isDarkMode,
              items: [
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items, required bool isDarkMode}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white70 : Colors.black54)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white, borderRadius: BorderRadius.circular(15)),
            child: Column(children: items),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value, bool isDarkMode) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: isDarkMode ? Colors.white : Colors.black87)),
    );
  }
}
