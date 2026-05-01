import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // আপনার আইপি অ্যাড্রেস সরাসরি সেট করা হলো
  static const String serverIp = '192.168.0.104';
  static const String baseUrl = 'http://$serverIp:8000/api/accounts/';

  // Sign-up method
  Future<void> signup(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('${baseUrl}signup/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 201) {
      final errorData = jsonDecode(response.body);
      String errorMessage = errorData.toString();
      if (errorData is Map) {
        errorMessage = errorData.values.first.toString();
      }
      throw Exception(errorMessage);
    }
  }

  // Login method
  Future<Map<String, dynamic>> login(String identifier, String password) async {
    // এখানে আমরা 'username' কি (key) ব্যবহার করছি। 
    // যদি আপনার ব্যাকএন্ডে ইমেইল লাগে, তবে এই 'username' বদলে 'email' লিখতে হবে।
    final response = await http.post(
      Uri.parse('${baseUrl}login/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": identifier,
        "password": password
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      // যদি রেসপন্স JSON না হয়ে HTML হয়, তবে এটি হ্যান্ডেল করবে
      try {
        final errorData = jsonDecode(response.body);
        String errorMessage = "Login failed";
        if (errorData is Map) {
          errorMessage = errorData['non_field_errors']?[0] ?? 
                         errorData['detail'] ?? 
                         errorData.values.first.toString();
        }
        throw Exception(errorMessage);
      } catch (e) {
        // যদি JSON ডিকোড করতে না পারে (HTML আসলে)
        throw Exception("Server Error (${response.statusCode}). Please check if the login URL is correct on the backend.");
      }
    }
  }
}
