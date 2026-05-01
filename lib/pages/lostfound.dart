import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';

class LostAndFoundPage extends StatefulWidget {
  const LostAndFoundPage({super.key});

  @override
  State<LostAndFoundPage> createState() => _LostAndFoundPageState();
}

class _LostAndFoundPageState extends State<LostAndFoundPage> {
  final String baseUrl = "http://192.168.0.104:8000";
  List items = [];
  bool isLoading = true;
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/lostfound/'));
      if (response.statusCode == 200) {
        setState(() {
          items = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching items: $e");
      setState(() => isLoading = false);
    }
  }

  void _showAddPostDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final locationController = TextEditingController();
    final phoneController = TextEditingController();
    String itemType = 'Lost';
    DateTime selectedDate = DateTime.now();
    _selectedImage = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Report Lost/Found Item", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                DropdownButton<String>(
                  value: itemType,
                  isExpanded: true,
                  items: ['Lost', 'Found'].map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                  onChanged: (val) => setModalState(() => itemType = val!),
                ),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: "Item Name")),
                TextField(controller: descController, decoration: const InputDecoration(labelText: "Description"), maxLines: 2),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: "Location")),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone Number"), keyboardType: TextInputType.phone),
                const SizedBox(height: 15),
                
                // Image Picker Preview
                GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setModalState(() => _selectedImage = image);
                    }
                  },
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: _selectedImage == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                              Text("Add Item Photo", style: TextStyle(color: Colors.grey)),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(File(_selectedImage!.path), fit: BoxFit.cover),
                          ),
                  ),
                ),
                
                const SizedBox(height: 15),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, minimumSize: const Size(double.infinity, 50)),
                  onPressed: () async {
                    if (titleController.text.isEmpty || phoneController.text.isEmpty) return;
                    
                    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/lostfound/'));
                    request.fields['title'] = titleController.text;
                    request.fields['description'] = descController.text;
                    request.fields['item_type'] = itemType;
                    request.fields['location'] = locationController.text;
                    request.fields['phone_number'] = phoneController.text;
                    request.fields['date'] = DateFormat('yyyy-MM-dd').format(selectedDate);
                    request.fields['time'] = "12:00:00";

                    if (_selectedImage != null) {
                      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));
                    }

                    var streamedResponse = await request.send();
                    var response = await http.Response.fromStream(streamedResponse);

                    if (response.statusCode == 201) {
                      Navigator.pop(context);
                      _fetchItems();
                    }
                  },
                  child: const Text("Post Report", style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Lost & Found Feed", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.add_box_outlined, color: Colors.black), onPressed: _showAddPostDialog)],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _fetchItems,
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildItemPost(items[index]);
              },
            ),
          ),
    );
  }

  Widget _buildItemPost(Map item) {
    bool isLost = item['item_type'] == 'Lost';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: isLost ? Colors.red : Colors.green,
              child: Icon(isLost ? Icons.search : Icons.check, color: Colors.white),
            ),
            title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${item['item_type']} • ${item['date']} • ${item['location']}"),
            trailing: IconButton(
              icon: const Icon(Icons.phone, color: Colors.blue),
              onPressed: () => launchUrl(Uri.parse("tel:${item['phone_number']}")),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: Text(item['description']),
          ),
          if (item['image'] != null)
            Image.network(
              item['image'].startsWith('http') ? item['image'] : "$baseUrl${item['image']}",
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const SizedBox(),
            ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _postActionButton(Icons.comment_outlined, "Comment (${item['comment_count']})", onTap: () => _showComments(item)),
                _postActionButton(Icons.share_outlined, "Share"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _postActionButton(IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[700]),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  void _showComments(Map item) {
    final commentController = TextEditingController();
    int? replyingToId;
    String replyingToName = "";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text("Comments", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: item['comments'].length,
                  itemBuilder: (context, i) {
                    return _buildCommentTile(item['comments'][i], (id, name) {
                      setModalState(() {
                        replyingToId = id;
                        replyingToName = name;
                      });
                    });
                  },
                ),
              ),
              if (replyingToId != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.grey[200],
                  child: Row(
                    children: [
                      Expanded(child: Text("Replying to $replyingToName", style: const TextStyle(fontSize: 12))),
                      IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () => setModalState(() => replyingToId = null)),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(child: TextField(controller: commentController, decoration: const InputDecoration(hintText: "Write a comment..."))),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.blue),
                    onPressed: () async {
                      if (commentController.text.isEmpty) return;
                      final response = await http.post(
                        Uri.parse('$baseUrl/api/lostfound/${item['id']}/add_comment/'),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({
                          'text': commentController.text,
                          'user_name': 'User',
                          'parent_id': replyingToId,
                        }),
                      );
                      if (response.statusCode == 201) {
                        commentController.clear();
                        _fetchItems();
                        Navigator.pop(context);
                      }
                    },
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentTile(Map comment, Function(int, String) onReply, {double depth = 0}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 20, top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(radius: 15, child: Icon(Icons.person, size: 15)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(comment['user_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(comment['text']),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => onReply(comment['id'], comment['user_name']),
                      child: const Text("Reply", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (comment['replies'] != null)
          ...comment['replies'].map<Widget>((reply) => _buildCommentTile(reply, onReply, depth: depth + 1)).toList(),
      ],
    );
  }
}
