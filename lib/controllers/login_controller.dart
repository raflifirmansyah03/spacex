import 'dart:convert'; // Tambahkan ini untuk jsonEncode

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

import 'dashboard_controller.dart';

class LoginController extends GetxController {
  // Tempat menaruh logika/state halaman Login nantinya
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  final temp = GetStorage();

  void login() async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text,
          'password': passwordController.text,
        }),
      );

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final name = responseData['user']['name'].toString();
        final userEmail = responseData['user']['email'].toString();
        final accessToken = responseData['access_token'].toString();

        Get.snackbar(
          "Success", // title
          "Selamat Datang, $name", // message
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        await temp.write('name', name);
        await temp.write('email', userEmail);
        await temp.write('accessToken', accessToken);

        if (Get.isRegistered<DashboardController>()) {
          final dashboardController = Get.find<DashboardController>();
          dashboardController.username.value = name;
          dashboardController.email.value = userEmail;
          dashboardController.token.value = accessToken;
        }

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
