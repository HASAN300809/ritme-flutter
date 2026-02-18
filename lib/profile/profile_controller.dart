import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lite_storage/lite_storage.dart';

import '../mediator/i_mediator.dart';

part 'profile_view.dart';

class ProfileController extends GetxController {
  final IMediator _mediator;

  ProfileController(this._mediator);

  // Theme mode observable
  static final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  // Stats
  final RxInt totalAgendas = 0.obs;
  final RxInt upcomingAgendas = 0.obs;
  final RxInt pastAgendas = 0.obs;

  // Profile name observable
  final RxString userName = 'Hasan Abdurrahman'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadThemePreference();
    _loadProfileData();
    _loadStats();
  }

  // Refresh stats when called
  void refreshStats() {
    _loadStats();
  }

  void _loadProfileData() {
    final savedName = LiteStorage.read('user_name');
    if (savedName != null) {
      userName.value = savedName as String;
    }
  }

  void editProfileName() {
    final nameController = TextEditingController(text: userName.value);
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Profile Name',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2C46),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Enter your name',
                  hintStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF028960)),
                  ),
                ),
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel', style: TextStyle(fontFamily: 'Poppins', color: Colors.grey)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.trim().isNotEmpty) {
                        userName.value = nameController.text.trim();
                        LiteStorage.write('user_name', userName.value);
                        Get.back();
                        Get.snackbar('Success', 'Profile name updated', snackPosition: SnackPosition.BOTTOM);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF028960),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Save', style: TextStyle(fontFamily: 'Poppins')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _loadThemePreference() {
    final savedTheme = LiteStorage.read('theme_mode');
    if (savedTheme != null) {
      switch (savedTheme) {
        case 'light':
          themeMode.value = ThemeMode.light;
          break;
        case 'dark':
          themeMode.value = ThemeMode.dark;
          break;
        default:
          themeMode.value = ThemeMode.system;
      }
    }
  }

  void _loadStats() {
    final agendas = _mediator.data.agendaItems;
    totalAgendas.value = agendas.length;

    final now = DateTime.now();
    upcomingAgendas.value = agendas.where((a) {
      final dateTime = DateTime.parse(a['dateTime'] as String);
      return dateTime.isAfter(now);
    }).length;

    pastAgendas.value = totalAgendas.value - upcomingAgendas.value;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);

    // Save preference
    String themeName;
    switch (mode) {
      case ThemeMode.light:
        themeName = 'light';
        break;
      case ThemeMode.dark:
        themeName = 'dark';
        break;
      default:
        themeName = 'system';
    }
    LiteStorage.write('theme_mode', themeName);
  }

  void clearAllData() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Clear All Data',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2C46),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Are you sure you want to clear all agendas and summaries? This action cannot be undone.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF028960),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      // Clear agendas
                      final agendas = List<Map<String, dynamic>>.from(_mediator.data.agendaItems);
                      for (final agenda in agendas) {
                        _mediator.data.removeAgendaItem(agenda['id'] as int);
                      }

                      // Clear from storage
                      LiteStorage.write('agendas', <Map<String, dynamic>>[]);
                      LiteStorage.write('summaries', <Map<String, dynamic>>[]);

                      _loadStats();
                      Get.back();
                      Get.snackbar(
                        'Data Cleared',
                        'All agendas and summaries have been removed',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red.withValues(alpha: 0.8),
                        colorText: Colors.white,
                      );
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showStorageInfo() {
    final agendaCount = _mediator.data.agendaItems.length;
    final summaryCount = _mediator.data.summaryItems.length;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Storage Information',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2C46),
                ),
              ),
              const SizedBox(height: 16),
              _buildStorageInfoRow(Icons.event_note_rounded, 'Agendas', '$agendaCount items'),
              const SizedBox(height: 12),
              _buildStorageInfoRow(Icons.article_rounded, 'Summaries', '$summaryCount items'),
              const SizedBox(height: 24),
              const Text(
                'Note: All data is stored locally on this device and is not synchronized with any server.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Colors.black45,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF028960),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorageInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF028960)),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  static Widget build() => _ProfileView();
  static Bindings bindings(IMediator mediator) => BindingsBuilder(() => Get.lazyPut(() => ProfileController(mediator)));
}