import 'dart:convert' as convert;

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../binding/dashboard.dart';

class DashboardController extends GetxController {
  final GetStorage temp = GetStorage();
  final username = ''.obs;
  final email = ''.obs;
  final token = ''.obs;
  final isLoading = false.obs;
  final totalUser = 0.obs;
  final totalRuangan = 0.obs;
  final totalBooking = 0.obs;
  final tersedia = 0.obs;
  final dashboardError = ''.obs;

  final selectedTab = 0.obs;
  final selectedCategory = 'Semua'.obs;
  final searchText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    username.value = temp.read('name') ?? '';
    email.value = temp.read('email') ?? '';
    token.value = temp.read('accessToken') ?? '';
    fetchDashboard();
  }

  void fetchDashboard() async {
    if (isLoading.value) return;
    isLoading.value = true;
    dashboardError.value = '';
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/dashboard'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${token.value}',
        },
      );

      if (response.statusCode == 200) {
        final responseBody = convert.jsonDecode(response.body);
        final data = DashboardModel.fromJson(responseBody);

        totalUser.value = data.totalUser;
        totalRuangan.value = data.totalRuangan;
        totalBooking.value = data.totalBooking;
        tersedia.value = data.ruanganTersedia;
      } else {
        dashboardError.value =
            'Gagal memuat jumlah alat (HTTP ${response.statusCode}).';
      }
    } catch (e) {
      dashboardError.value = 'Gagal memuat jumlah alat: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
