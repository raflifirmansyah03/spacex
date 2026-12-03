import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class ProfileController extends GetxController {
  final _storage = GetStorage();
  final profile = <String, dynamic>{}.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    if (isLoading.value) return;

    final token = _storage.read('accessToken')?.toString();
    if (token == null || token.isEmpty) {
      errorMessage.value = 'Token login tidak ditemukan. Silakan login ulang.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        errorMessage.value =
            'Gagal memuat profil (HTTP ${response.statusCode}).';
        return;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons bukan objek JSON.');
      }

      final userData = decoded['user'] ?? decoded['data'] ?? decoded;
      if (userData is! Map) {
        throw const FormatException('Data pengguna tidak ditemukan.');
      }

      profile.assignAll(Map<String, dynamic>.from(userData));
    } on FormatException catch (error) {
      errorMessage.value = 'Format data profil tidak sesuai: ${error.message}';
    } catch (error) {
      errorMessage.value = 'Tidak dapat memuat profil: $error';
    } finally {
      isLoading.value = false;
    }
  }
}