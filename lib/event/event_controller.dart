import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../mediator/i_mediator.dart';

part 'event_view.dart';

class EventController extends GetxController {
  final IMediator _mediator;

  EventController(this._mediator);

  // Observable state
  final RxList<Map<String, dynamic>> events = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final searchController = TextEditingController();

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<TimeOfDay> selectedTime = TimeOfDay.now().obs;

  // Edit mode
  final RxnInt editingId = RxnInt();

  @override
  void onInit() {
    super.onInit();
    _loadEvents();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    searchController.dispose();
    super.onClose();
  }

  // Filtered events based on search query
  List<Map<String, dynamic>> get filteredEvents {
    if (searchQuery.value.isEmpty) return events;
    return events.where((event) {
      final title = (event['title'] as String).toLowerCase();
      final desc = (event['description'] as String?)?.toLowerCase() ?? '';
      final query = searchQuery.value.toLowerCase();
      return title.contains(query) || desc.contains(query);
    }).toList();
  }

  // Group events by date
  Map<String, List<Map<String, dynamic>>> get groupedEvents {
    final Map<String, List<Map<String, dynamic>>> groups = {};
    for (var event in filteredEvents) {
      final date = DateTime.parse(event['dateTime'] as String);
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      if (groups[dateKey] == null) {
        groups[dateKey] = [];
      }
      groups[dateKey]!.add(event);
    }
    return groups;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void _loadEvents() {
    events.assignAll(_mediator.data.agendaItems);
    _sortEvents();
  }

  void _sortEvents() {
    events.sort((a, b) {
      final dateA = DateTime.parse(a['dateTime'] as String);
      final dateB = DateTime.parse(b['dateTime'] as String);
      return dateA.compareTo(dateB);
    });
  }

  void showAddEventSheet(BuildContext context) {
    _resetForm();
    _showFormSheet(context, isEdit: false);
  }

  void showEditEventSheet(BuildContext context, Map<String, dynamic> event) {
    editingId.value = event['id'] as int;
    titleController.text = event['title'] as String;
    descriptionController.text = event['description'] as String? ?? '';
    final dateTime = DateTime.parse(event['dateTime'] as String);
    selectedDate.value = dateTime;
    selectedTime.value = TimeOfDay.fromDateTime(dateTime);
    _showFormSheet(context, isEdit: true);
  }

  void _showFormSheet(BuildContext context, {required bool isEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EventFormSheet(isEdit: isEdit),
    );
  }

  void _resetForm() {
    editingId.value = null;
    titleController.clear();
    descriptionController.clear();
    selectedDate.value = DateTime.now();
    selectedTime.value = TimeOfDay.now();
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF028960), // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Color(0xFF1F2C46), // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF028960), // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedDate.value = picked;
    }
  }

  Future<void> pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime.value,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF028960), // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Color(0xFF1F2C46), // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF028960), // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectedTime.value = picked;
    }
  }

  void saveEvent() {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Title cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    final dateTime = DateTime(
      selectedDate.value.year,
      selectedDate.value.month,
      selectedDate.value.day,
      selectedTime.value.hour,
      selectedTime.value.minute,
    );

    final event = {
      'id': editingId.value ?? DateTime.now().millisecondsSinceEpoch,
      'title': titleController.text.trim(),
      'description': descriptionController.text.trim(),
      'dateTime': dateTime.toIso8601String(),
      'createdAt': DateTime.now().toIso8601String(),
    };

    if (editingId.value != null) {
      _mediator.data.updateAgendaItem(event);
      Get.snackbar(
        'Success',
        'Event updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } else {
      _mediator.data.addAgendaItem(event);
      Get.snackbar(
        'Success',
        'Event added',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }

    _loadEvents();
    Get.back();
    _resetForm();
  }

  void deleteEvent(int id) {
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
                'Delete Event',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2C46),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Are you sure you want to delete this event?',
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
                      _mediator.data.removeAgendaItem(id);
                      _loadEvents();
                      Get.back();
                      Get.snackbar(
                        'Deleted',
                        'Event removed',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red.withValues(alpha: 0.8),
                        colorText: Colors.white,
                      );
                    },
                    child: const Text(
                      'Delete',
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

  String formatDate(String isoDate) {
    final date = DateTime.parse(isoDate);
    return DateFormat('EEE, dd MMM yyyy').format(date);
  }

  String formatTime(String isoDate) {
    final date = DateTime.parse(isoDate);
    return DateFormat('HH:mm').format(date);
  }

  bool isUpcoming(String isoDate) {
    final date = DateTime.parse(isoDate);
    return date.isAfter(DateTime.now());
  }

  static Widget build() => EventView();
  static Bindings bindings(IMediator mediator) => BindingsBuilder(() => Get.lazyPut(() => EventController(mediator)));
}
