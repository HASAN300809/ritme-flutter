import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../event/event_controller.dart';
import '../mediator/i_mediator.dart';
import '../profile/profile_controller.dart';
import '../summary/summary_controller.dart';

part 'home_view.dart';

class HomeController extends GetxController {
  // Current tab index
  final RxInt currentIndex = 0.obs;
  
  // Calendar state
  final Rx<DateTime> focusedDate = DateTime.now().obs;
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);

  void nextMonth() {
    focusedDate.value = DateTime(focusedDate.value.year, focusedDate.value.month + 1, 1);
  }

  void previousMonth() {
    focusedDate.value = DateTime(focusedDate.value.year, focusedDate.value.month - 1, 1);
  }

  // Tab pages
  final List<Widget> pages = [
    const HomeDashboardView(),
    EventController.build(),
    SummaryController.build(),
    ProfileController.build()
  ];

  void changeTab(int index) {
    currentIndex.value = index;
    
    // Refresh stats if moving to profile tab
    if (index == 3) {
      try {
        Get.find<ProfileController>().refreshStats();
      } catch (e) {
        // Controller might not be initialized yet
      }
    }
  }


  static Widget build() => const _HomeView();

  static Bindings bindings(IMediator mediator) => BindingsBuilder(() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => EventController(mediator));
    Get.lazyPut(() => SummaryController(mediator));
    Get.lazyPut(() => ProfileController(mediator));
  });

  static const String goToSummary = 'goToSummary';
}