import 'dart:convert'; // Tambahkan ini untuk jsonEncode

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class RegisterController extends GetxController {
  // Tempat menaruh logika/state halaman Login nantinya
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var usernameController = TextEditingController();


  void register() async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': usernameController.text,
          'email': emailController.text,
          'password': passwordController.text,
        }),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        Get.snackbar(
          "Success", // title
          "Selamat Datang, " + responseData['user']['name'], // message
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offNamed('/dashboard');
      } else {
        Get.snackbar(
          "Error",
          "Login gagal. Silakan coba lagi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        print('Login gagal: ${response.statusCode}');
      }

      print(response.body);
    } catch (e) {
      print(e);
    }
  }
}
