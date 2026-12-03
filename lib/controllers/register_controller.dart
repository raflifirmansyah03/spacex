import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class RegisterController extends GetxController {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var usernameController = TextEditingController();
  final temp = GetStorage();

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

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final user = responseData['user'] as Map<String, dynamic>;
        final name = user['name'].toString();
        final email = user['email'].toString();
        final accessToken = responseData['access_token'].toString();

        await temp.write('name', name);
        await temp.write('email', email);
        await temp.write('accessToken', accessToken);

        Get.snackbar(
          "Success",
          "Selamat Datang, $name",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offNamed('/dashboard');
      } else {
        Get.snackbar(
          "Error",
          "Registrasi gagal. Silakan coba lagi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Registrasi gagal. Periksa koneksi dan coba lagi.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
