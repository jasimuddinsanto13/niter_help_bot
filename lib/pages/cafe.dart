import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:nccapp/cart_provider.dart';
import 'package:nccapp/pages/cafe_cart.dart';
import 'package:nccapp/pages/cafe_profile.dart';

class CafeteriaPage extends StatefulWidget {
  const CafeteriaPage({super.key});

  @override
  State<CafeteriaPage> createState() => _CafeteriaPageState();
}

class _CafeteriaPageState extends State<CafeteriaPage> {
  List categories = [];
  List foods = [];
  bool isLoading = true;
  final String baseUrl = "http://192.168.0.104:8000";

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final catResponse = await http.get(Uri.parse('$baseUrl/api/cafeteria/categories/'));
      final foodResponse = await http.get(Uri.parse('$baseUrl/api/cafeteria/foods/'));

      if (catResponse.statusCode == 200 && foodResponse.statusCode == 200) {
        setState(() {
          categories = json.decode(catResponse.body);
          foods = json.decode(foodResponse.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching cafeteria data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Delicious food for you",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    // Promo Banner
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        image: const DecorationImage(
                          image: NetworkImage(
                              "https://img.freepik.com/free-vector/flat-food-sale-banner-template_23-2149108163.jpg"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Categories
                    categories.isEmpty 
                    ? const SizedBox()
                    : SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          return _buildCategory(categories[index]['name'], index == 0);
                        },
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Food Grid
                    foods.isEmpty
                    ? Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 50),
                            Icon(Icons.fastfood_outlined, size: 80, color: Colors.grey[300]),
                            const SizedBox(height: 10),
                            const Text("No food available right now", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: foods.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemBuilder: (context, index) {
                          final food = foods[index];
                          return _buildFoodCard(
                            context,
                            food['id'].toString(),
                            food['name'],
                            food['price'].toString(),
                            food['rating'].toString(),
                            food['cooking_time'] ?? "15 min",
                            food['image'].startsWith('http') ? food['image'] : "$baseUrl${food['image']}",
                            food['description'] ?? ""
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const CafeCartPage()));
          } else if (index == 4) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const CafeProfilePage()));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Fav"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildCategory(String name, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(right: 30),
      child: Column(
        children: [
          Text(name,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.orange : Colors.grey)),
          if (isActive)
            Container(
                margin: const EdgeInsets.only(top: 5),
                height: 3,
                width: 30,
                color: Colors.orange)
        ],
      ),
    );
  }

  Widget _buildFoodCard(BuildContext context, String id, String name, String price, String rating, String time, String img, String desc) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodDetailPage(food: {
              'id': id,
              'name': name,
              'price': price,
              'rating': rating,
              'time': time,
              'image': img,
              'description': desc,
            }),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Hero(
              tag: name,
              child: ClipOval(
                child: Image.network(img, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.fastfood, size: 40)),
              ),
            ),
            const SizedBox(height: 12),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Text("৳ $price",
                style: const TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class FoodDetailPage extends StatefulWidget {
  final Map<String, String> food;
  const FoodDetailPage({super.key, required this.food});

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  height: 400,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 80),
                    child: Hero(
                      tag: widget.food['name']!,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.network(widget.food['image']!, width: 320, height: 280, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.food['name']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const Text("Cafeteria Special", style: TextStyle(color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange, size: 20),
                          Text(widget.food['rating']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text("${widget.food['time']} to Cook", style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
                  const SizedBox(height: 30),
                  const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    widget.food['description']!.isEmpty 
                    ? "Our special dish is prepared with fresh ingredients and authentic spices."
                    : widget.food['description']!,
                    style: const TextStyle(color: Colors.grey, height: 1.5),
                  ),
                  const SizedBox(height: 100), // Space for bottom bar
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Price", style: TextStyle(color: Colors.grey, fontSize: 14)),
                Text("৳ ${widget.food['price']}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(
              width: 180,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  final cart = Provider.of<CartProvider>(context, listen: false);
                  cart.addToCart({
                    'id': int.tryParse(widget.food['id'] ?? '0') ?? 0,
                    'name': widget.food['name'],
                    'price': widget.food['price'],
                    'image': widget.food['image'],
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${widget.food['name']} added to cart!"),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: "View Cart",
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CafeCartPage())),
                      ),
                    )
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("Add to Cart", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
