part of 'home_controller.dart';

class _HomeView extends GetView<HomeController> {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() => IndexedStack(index: controller.currentIndex.value, children: controller.pages)),
      bottomNavigationBar: _buildBottomNavBar(theme),
    );
  }

  Widget _buildBottomNavBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: const Color(0xFFE0E0E0).withValues(alpha: 0.5))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF028960), // Dark Green
          unselectedItemColor: const Color(0xFF9E9E9E),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined, size: 28),
              activeIcon: const Icon(Icons.home_rounded, size: 28),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined, size: 28),
              activeIcon: const Icon(Icons.calendar_month_rounded, size: 28),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.auto_awesome_outlined, size: 28),
              activeIcon: const Icon(Icons.auto_awesome_rounded, size: 28),
              label: 'AI',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline_rounded, size: 28),
              activeIcon: const Icon(Icons.person_rounded, size: 28),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboardView extends GetView<HomeController> {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final eventController = Get.find<EventController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 8),
              _buildSectionTitle('Calender'),
              const SizedBox(height: 16),
              _buildCalendar(eventController),
              const SizedBox(height: 32),
              _buildSectionTitle('Recent Event'),
              const SizedBox(height: 16),
              _buildRecentEventList(eventController),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Ritme',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Color(0xFF028960),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, size: 28),
            color: const Color(0xFF1F2C46),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
          color: Color(0xFF1F2C46),
        ),
      ),
    );
  }

  Widget _buildCalendar(EventController eventController) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        children: [
          // Month Navigation
          Obx(() {
            final focused = controller.focusedDate.value;
            final monthName = _getMonthName(focused.month);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: controller.previousMonth,
                  icon: const Icon(Icons.chevron_left, color: Color(0xFF1F2C46)),
                ),
                Text(
                  '$monthName ${focused.year}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF1F2C46),
                  ),
                ),
                IconButton(
                  onPressed: controller.nextMonth,
                  icon: const Icon(Icons.chevron_right, color: Color(0xFF1F2C46)),
                ),
              ],
            );
          }),
          const SizedBox(height: 16),
          // Weekdays Header
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _WeekdayLabel('SUN'),
                _WeekdayLabel('MON'),
                _WeekdayLabel('TUE'),
                _WeekdayLabel('WED'),
                _WeekdayLabel('THU'),
                _WeekdayLabel('FRI'),
                _WeekdayLabel('SAT'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFFF5F5F5)),
          const SizedBox(height: 16),
          // Days Grid
          Obx(() => _buildCalendarGrid(eventController)),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(EventController eventController) {
    final focused = controller.focusedDate.value;
    final firstDay = DateTime(focused.year, focused.month, 1);
    final daysInMonth = DateTime(focused.year, focused.month + 1, 0).day;
    final firstWeekday = firstDay.weekday % 7; // Sunday = 0

    final List<Widget> dayWidgets = [];

    // Previous month days
    final prevMonthLastDay = DateTime(focused.year, focused.month, 0).day;
    for (int i = firstWeekday - 1; i >= 0; i--) {
      dayWidgets.add(_buildDayCell(prevMonthLastDay - i, isCurrentMonth: false));
    }

    // Current month days
    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(focused.year, focused.month, i);
      final hasEvent = eventController.events.any((e) {
        final eventDate = DateTime.parse(e['dateTime'] as String);
        return eventDate.year == date.year && eventDate.month == date.month && eventDate.day == date.day;
      });
      dayWidgets.add(_buildDayCell(i, isCurrentMonth: true, hasEvent: hasEvent, date: date, eventController: eventController));
    }

    // Next month days
    final remainingCells = 42 - dayWidgets.length;
    for (int i = 1; i <= remainingCells; i++) {
      dayWidgets.add(_buildDayCell(i, isCurrentMonth: false));
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: dayWidgets,
    );
  }

  Widget _buildDayCell(int day, {bool isCurrentMonth = true, bool hasEvent = false, DateTime? date, EventController? eventController}) {
    final now = DateTime.now();
    final isToday = date != null && date.year == now.year && date.month == now.month && date.day == now.day;
    
    return GestureDetector(
      onTap: (hasEvent && date != null && eventController != null) 
          ? () => _showEventDialog(date, eventController) 
          : null,
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isToday ? const Color(0xFF028960) : (hasEvent ? const Color(0xFF028960).withOpacity(0.1) : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              day.toString(),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: isToday ? Colors.white : (isCurrentMonth ? const Color(0xFF1F2C46) : const Color(0xFFBBBBBB)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEventDialog(DateTime date, EventController eventController) {
    final filteredEvents = eventController.events.where((e) {
      final eventDate = DateTime.parse(e['dateTime'] as String);
      return eventDate.year == date.year && eventDate.month == date.month && eventDate.day == date.day;
    }).toList();

    if (filteredEvents.isEmpty) return;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_getMonthName(date.month)} ${date.day}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1F2C46),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFFBBBBBB)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...filteredEvents.map((event) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0F0F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF028960),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.calendar_today_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        (event['title'] as String?) ?? 'Untitled',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2C46),
                        ),
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentEventList(EventController eventController) {
    return Obx(() {
      final events = eventController.events;
      if (events.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'No events recently',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.grey),
            ),
          ),
        );
      }

      final displayedEvents = events.take(3).toList();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            ...displayedEvents.map((event) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildRecentEventCard(event, eventController),
            )),
            if (events.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.changeTab(1);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF028960),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text(
                      'See More',
                      style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildRecentEventCard(Map<String, dynamic> event, EventController eventController) {
    final dateTimeStr = event['dateTime'] as String;
    final dateTime = DateTime.parse(dateTimeStr);
    final now = DateTime.now();
    final difference = dateTime.difference(now).inDays;
    
    String timeLabel;
    if (difference < 0) {
      timeLabel = 'Completed';
    } else if (difference == 0) {
      timeLabel = 'Today';
    } else {
      timeLabel = '$difference days left';
    }

    return InkWell(
      onTap: () {
        eventController.selectedDate.value = dateTime;
        controller.changeTab(1);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF028960),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.calendar_today_rounded, color: Colors.white, size: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (event['title'] as String?) ?? 'Untitled',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: Color(0xFF1F2C46),
                    ),
                  ),
                  Text(
                    timeLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontFamily: 'Poppins',
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFBBBBBB)),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return names[month - 1];
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String label;
  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
            color: Color(0xFF9E9E9E),
          ),
        ),
      ),
    );
  }
}
