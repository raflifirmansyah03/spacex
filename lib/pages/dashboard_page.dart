import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_page.dart';

import '../controllers/dashboard_controller.dart';

const primary = Color(0xFF008577);
const darkGreen = Color(0xFF123F40);
const pageColor = Color(0xFFF3F6F6);

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Obx(
          () => IndexedStack(
            index: controller.selectedTab.value,
            children: [
              _InventoryTab(controller: controller),
              _OtherTab(controller: controller, index: 1),
              _OtherTab(controller: controller, index: 2),
              ProfilePage(),
            ],
          ),
        ),
      ),
      // Navigasi bawah: Inventaris, E-Dismantle, Service Armada, Account.
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.selectedTab.value,
          onTap: (index) => controller.selectedTab.value = index,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: primary,
          unselectedItemColor: const Color(0xFF71848A),
          selectedFontSize: 10,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              label: 'Inventaris',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.recycling_outlined),
              label: 'E-Dismantle',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              label: 'Service Armada',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryTab extends StatefulWidget {
  const _InventoryTab({required this.controller});

  final DashboardController controller;

  @override
  State<_InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<_InventoryTab> {
  late final TextEditingController _searchController;

  DashboardController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 20),
          _summaryCard(),
          const SizedBox(height: 12),
          _calibrationNotice(),
          const SizedBox(height: 14),
          _searchBox(),
          const SizedBox(height: 12),
          _filters(),
          const SizedBox(height: 18),
          _assetList(),
        ],
      ),
    );
  }

  // Header dan tombol notifikasi.
  Widget _header() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ASET TEKNISI ISP',
                style: TextStyle(
                  color: primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Inventaris',
                style: TextStyle(
                  color: Color(0xFF19333D),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Kelola alat kerja untuk operasional jaringan.',
                style: TextStyle(color: Color(0xFF74858B), fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF19333D),
          ),
          onPressed: () => _notify('Notifikasi', 'Belum ada notifikasi baru.'),
          icon: const Icon(Icons.notifications_none),
        ),
      ],
    );
  }

  // Kartu ringkasan total aset.
  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total aset alat kerja',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '1.248 unit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.location_on_outlined, color: Colors.white, size: 15),
              SizedBox(width: 4),
              Text(
                'Gudang utama',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ],
          ),
          Divider(color: Colors.white24, height: 18),
          Row(
            children: [
              Expanded(child: _SummaryValue('Siap digunakan', '1.186')),
              Expanded(child: _SummaryValue('Dalam perawatan', '62')),
            ],
          ),
        ],
      ),
    );
  }

  // Peringatan jadwal kalibrasi.
  Widget _calibrationNotice() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _notify('Kalibrasi', 'Daftar alat yang perlu kalibrasi.'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1DF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFB96813)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                '8 alat perlu kalibrasi berkala',
                style: TextStyle(color: Color(0xFF8A4B0B), fontSize: 12),
              ),
            ),
            Icon(Icons.chevron_right, color: Color(0xFF8A4B0B)),
          ],
        ),
      ),
    );
  }

  // Kolom pencarian dan tombol tambah aset.
  Widget _searchBox() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (value) => controller.searchText.value = value,
            decoration: InputDecoration(
              hintText: 'Cari nama atau kode aset',
              hintStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 48,
          width: 48,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            onPressed: () =>
                _notify('Tambah aset', 'Form tambah aset belum dihubungkan.'),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  // Filter kategori aset.
  Widget _filters() {
    return Obx(
      () => Wrap(
        spacing: 8,
        children: ['Semua', 'Alat ukur', 'Alat instalasi'].map((category) {
          final selected = controller.selectedCategory.value == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) => controller.selectedCategory.value = category,
            selectedColor: darkGreen,
            backgroundColor: Colors.white,
            side: BorderSide.none,
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF536970),
              fontSize: 11,
            ),
          );
        }).toList(),
      ),
    );
  }

  // Daftar aset yang mengikuti pencarian dan kategori.
  Widget _assetList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Daftar alat kerja',
                style: TextStyle(
                  color: Color(0xFF19333D),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                controller.selectedCategory.value = 'Semua';
                controller.searchText.value = '';
                _searchController.clear();
              },
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        Obx(() {
          final query = controller.searchText.value.toLowerCase();
          final category = controller.selectedCategory.value;
          final assets = [
            AssetItem(
              'Fusion Splicer',
              'AST-001',
              'Alat instalasi',
              'Tersedia',
              controller.totalRuangan.value,
              Icons.inventory_2_outlined,
              primary,
              const Color(0xFFE7F3F0),
            ),
            AssetItem(
              'Optical Power Meter',
              'AST-002',
              'Alat ukur',
              'Perlu kalibrasi',
              controller.totalBooking.value,
              Icons.speed,
              const Color(0xFFB96813),
              const Color(0xFFFFF1DF),
            ),
            AssetItem(
              'OTDR',
              'AST-003',
              'Alat ukur',
              'Tersedia',
              controller.tersedia.value,
              Icons.fact_check_outlined,
              primary,
              const Color(0xFFE7F3F0),
            ),
            AssetItem(
              'LAN Cable Tester',
              'AST-004',
              'Alat ukur',
              'Tersedia',
              controller.totalUser.value,
              Icons.fact_check_outlined,
              primary,
              const Color(0xFFE7F3F0),
            ),
          ];
          final results = assets.where((asset) {
            final matchesCategory =
                category == 'Semua' || asset.category == category;
            final matchesSearch =
                asset.name.toLowerCase().contains(query) ||
                asset.code.toLowerCase().contains(query);
            return matchesCategory && matchesSearch;
          }).toList();

          return Column(
            children: [
              if (controller.dashboardError.value.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1DF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    controller.dashboardError.value,
                    style: const TextStyle(
                      color: Color(0xFF8A4B0B),
                      fontSize: 11,
                    ),
                  ),
                ),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Aset tidak ditemukan.')),
                )
              else
                ...results.map(_assetCard),
            ],
          );
        }),
      ],
    );
  }

  // Kartu satu aset.
  Widget _assetCard(AssetItem asset) {
    final ready = asset.status == 'Tersedia';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: asset.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(asset.icon, color: asset.iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  style: const TextStyle(
                    color: Color(0xFF19333D),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${asset.code} · ${asset.category}',
                  style: const TextStyle(color: Color(0xFF71848A), fontSize: 9),
                ),
                Text(
                  asset.status,
                  style: TextStyle(
                    color: ready ? primary : const Color(0xFFB96813),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${asset.quantity}',
                style: const TextStyle(
                  color: Color(0xFF19333D),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'unit',
                style: TextStyle(color: Color(0xFF71848A), fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _notify(String title, String message) {
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Konten tab selain Inventaris.
class _OtherTab extends StatelessWidget {
  const _OtherTab({required this.controller, required this.index});

  final DashboardController controller;
  final int index;

  static const titles = [
    'Inventaris',
    'E-Dismantle',
    'Service Armada',
    'Account',
  ];
  static const icons = [
    Icons.inventory_2_outlined,
    Icons.recycling_outlined,
    Icons.local_shipping_outlined,
    Icons.person_outline,
  ];
  static const descriptions = [
    '',
    'Kelola aset yang masuk proses E-Dismantle.',
    'Lihat informasi layanan armada.',
    'Informasi akun pengguna.',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icons[index], size: 56, color: primary),
            const SizedBox(height: 16),
            Text(
              titles[index],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(descriptions[index], textAlign: TextAlign.center),
            if (index == 3) ...[
              const SizedBox(height: 20),
              Obx(
                () => Text(
                  '${controller.username.value}\n${controller.email.value}',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Get.offAllNamed('/login'),
                child: const Text('Logout'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Data inventaris yang ditampilkan dari nilai statistik dashboard.
class AssetItem {
  const AssetItem(
    this.name,
    this.code,
    this.category,
    this.status,
    this.quantity,
    this.icon,
    this.iconColor,
    this.background,
  );

  final String name;
  final String code;
  final String category;
  final String status;
  final int quantity;
  final IconData icon;
  final Color iconColor;
  final Color background;
}
