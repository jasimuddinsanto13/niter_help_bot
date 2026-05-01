import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class CafeProfilePage extends StatefulWidget {
  const CafeProfilePage({super.key});

  @override
  State<CafeProfilePage> createState() => _CafeProfilePageState();
}

class _CafeProfilePageState extends State<CafeProfilePage> {
  List recentOrders = [];
  bool isLoading = true;
  final String baseUrl = "http://192.168.0.104:8000";
  
  int orderedCount = 0;
  int receivedCount = 0;
  int points = 0;

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/cafeteria/orders/'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          recentOrders = data;
          orderedCount = data.length;
          receivedCount = data.where((o) => o['status'] == 'Delivered').length;
          points = orderedCount * 10;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching profile data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Order History", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchProfileData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    // Stats Cards
                    Row(
                      children: [
                        _buildStatCard("Total Orders", orderedCount.toString(), Colors.blue),
                        _buildStatCard("Delivered", receivedCount.toString(), Colors.green),
                        _buildStatCard("Points", points.toString(), Colors.orange),
                      ],
                    ),
                    
                    const SizedBox(height: 30),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Recent Orders", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 15),
                    
                    recentOrders.isEmpty 
                    ? const Center(
                        child: Column(
                          children: [
                            SizedBox(height: 50),
                            Icon(Icons.history, size: 80, color: Colors.grey),
                            Text("No orders yet", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentOrders.length,
                        itemBuilder: (context, index) {
                          final order = recentOrders[index];
                          final items = order['items'] as List;
                          String itemNames = items.map((i) => "${i['quantity']}x ${i['food_name']}").join(", ");
                          
                          DateTime dt = DateTime.parse(order['created_at']);
                          String formattedDate = DateFormat('MMM dd, hh:mm a').format(dt);

                          return _buildOrderHistoryItem(
                            itemNames, 
                            formattedDate, 
                            order['status'], 
                            "৳ ${order['total_price']}"
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHistoryItem(String name, String date, String status, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
                ),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(status, style: TextStyle(
                  color: _getStatusColor(status), 
                  fontSize: 10,
                  fontWeight: FontWeight.bold
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.blue;
      case 'Preparing': return Colors.orange;
      case 'Ready': return Colors.purple;
      case 'Delivered': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }
}
