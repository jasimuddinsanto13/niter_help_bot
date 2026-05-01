import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:nccapp/constants/colors.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  final String baseUrl = "http://192.168.0.104:8000";
  List events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
  }

  Future<void> _fetchEvents() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/events/'));
      if (response.statusCode == 200) {
        setState(() {
          events = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching events: $e");
      setState(() => isLoading = false);
    }
  }

  void _showAddEventDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final venueController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Create New Event", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(controller: titleController, decoration: const InputDecoration(labelText: "Event Title")),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Short Description"), maxLines: 2),
              TextField(controller: venueController, decoration: const InputDecoration(labelText: "Venue")),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: Text("Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}")),
                  TextButton(onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
                    if (picked != null) setState(() => selectedDate = picked);
                  }, child: const Text("Pick Date")),
                ],
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, minimumSize: const Size(double.infinity, 50)),
                onPressed: () async {
                  final response = await http.post(
                    Uri.parse('$baseUrl/api/events/'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'title': titleController.text,
                      'description': descController.text,
                      'venue': venueController.text,
                      'date': DateFormat('yyyy-MM-dd').format(selectedDate),
                      'time': "12:00:00", // Default or add picker
                    }),
                  );
                  if (response.statusCode == 201) {
                    Navigator.pop(context);
                    _fetchEvents();
                  }
                },
                child: const Text("Post Event", style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 20),
            ],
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
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/home');
            }
          },
        ),
        title: const Text("Events Feed", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.add_box_outlined, color: Colors.black), onPressed: _showAddEventDialog)],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _fetchEvents,
            child: ListView.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return _buildEventPost(event);
              },
            ),
          ),
    );
  }

  Widget _buildEventPost(Map event) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          ListTile(
            leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.event, color: Colors.white)),
            title: Text(event['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${event['date']} • ${event['venue']}"),
            trailing: const Icon(Icons.more_horiz),
          ),
          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: Text(event['description']),
          ),
          // Image
          if (event['image'] != null)
            Image.network(
              event['image'].startsWith('http') ? event['image'] : "$baseUrl${event['image']}",
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const SizedBox(),
            ),
          // Action Buttons
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _postActionButton(Icons.favorite_border, "Like"),
                _postActionButton(Icons.comment_outlined, "Comment (${event['comment_count']})", onTap: () => _showComments(event)),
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

  void _showComments(Map event) {
    final commentController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text("Comments", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: event['comments'].length,
                  itemBuilder: (context, i) {
                    final comment = event['comments'][i];
                    return ListTile(
                      leading: const CircleAvatar(radius: 15, child: Icon(Icons.person, size: 15)),
                      title: Text(comment['user_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text(comment['text']),
                    );
                  },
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
                        Uri.parse('$baseUrl/api/events/${event['id']}/add_comment/'),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({'text': commentController.text, 'user_name': 'Shanto'}),
                      );
                      if (response.statusCode == 201) {
                        commentController.clear();
                        _fetchEvents(); // Refresh main list
                        Navigator.pop(context); // Close for now, or update local state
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
}
