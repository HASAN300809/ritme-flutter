part of 'event_controller.dart';

class EventView extends GetView<EventController> {
  const EventView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.white, // Force light background as requested
      body: Column(
        children: [
          // Custom Green Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 54, 24,20),
            decoration: const BoxDecoration(
              color: Color(0xFF028960),
            ),
            child: Column(
              children: [
                const Center(
                  child: Text(
                    'Events',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                // Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildSearchBar(theme),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                
                Obx(() {
                  final grouped = controller.groupedEvents;
                  
                  if (controller.events.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(theme),
                    );
                  }
                  
                  if (grouped.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildNoResultsState(theme),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, groupIndex) {
                        final dateKey = grouped.keys.elementAt(groupIndex);
                        final items = grouped[dateKey]!;
                        final date = DateTime.parse(dateKey);
                        final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                              child: Row(
                                children: [
                                  Text(
                                    isToday ? 'Today' : DateFormat('EEEE, dd MMM').format(date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Color(0xFF1F2C46),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(child: Divider(color: Color(0xFFEEEEEE))),
                                ],
                              ),
                            ),
                            ...items.map((event) {
                              final isUpcoming = controller.isUpcoming(event['dateTime']);
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Dismissible(
                                  key: Key(event['id'].toString()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(20)),
                                    child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                                  ),
                                  confirmDismiss: (direction) async {
                                    controller.deleteEvent(event['id']);
                                    return false;
                                  },
                                  child: _EventCard(
                                    event: event,
                                    isUpcoming: isUpcoming,
                                    onTap: () => controller.showEditEventSheet(context, event),
                                    onDelete: () => controller.deleteEvent(event['id']),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                          ],
                        );
                      },
                      childCount: grouped.length,
                    ),
                  );
                }),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.showAddEventSheet(context),
        backgroundColor: const Color(0xFF028960),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontFamily: 'Poppins',)),
        // elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          hintText: 'Search Events...',
          hintStyle: const TextStyle(color: Colors.black54, fontFamily: 'Poppins',),
          prefixIcon: const Icon(Icons.search_rounded, size: 22, color: Colors.black54),
          suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: Colors.black54),
                  onPressed: controller.clearSearch,
                )
              : const SizedBox.shrink()),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildNoResultsState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 80, color: Color(0xFFDDDDDD)),
            const SizedBox(height: 16),
            const Text(
              'No matching events',
              style: TextStyle(fontSize: 18, color: Colors.black54, fontWeight: FontWeight.w600, fontFamily: 'Poppins',),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search query',
              style: TextStyle(color: Colors.black45, fontFamily: 'Poppins',),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month_rounded, size: 120, color: Colors.grey.withValues(alpha: 0.2)),
          const SizedBox(height: 24),
          const Text(
            'No Events yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below to add your first event',
            style: TextStyle(color: Colors.grey, fontFamily: 'Poppins',),
          ),
          const SizedBox(height: 100), // Spacing to push it up a bit visually
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Map<String, dynamic> event;
  final bool isUpcoming;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _EventCard({
    required this.event,
    required this.isUpcoming,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EventController>();
    
    // Theme colors
    const greenColor = Color(0xFF028960);
    const lightGreenColor = Color(0xFF06A474);
    const pastBgColor = Color(0xFFFAFAFA);
    const darkTextColor = Color(0xFF1F2C46);
    const greyTextColor = Color(0xFF9E9E9E);
    
    // Conditional styling
    final titleColor = isUpcoming ? Colors.white : darkTextColor;
    final subtitleColor = isUpcoming ? Colors.white.withValues(alpha: 0.8) : greyTextColor;
    final iconColor = isUpcoming ? Colors.white.withValues(alpha: 0.8) : greyTextColor;
    
    // Date box styling
    final dateBoxColor = isUpcoming ? Colors.white.withValues(alpha: 0.2) : greenColor;
    const dateTextColor = Colors.white;
    
    // Delete button styling
    final deleteButtonBg = isUpcoming ? Colors.white : Colors.red;
    final deleteIconColor = isUpcoming ? Colors.white : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isUpcoming ? null : pastBgColor,
        gradient: isUpcoming 
          ? const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [greenColor, lightGreenColor],
            )
          : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isUpcoming ? Colors.transparent : const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Date Box
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: dateBoxColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('dd').format(DateTime.parse(event['dateTime'])),
                        style: const TextStyle(color: dateTextColor, fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Poppins'),
                      ),
                      Text(
                        DateFormat('MMM').format(DateTime.parse(event['dateTime'])),
                        style: const TextStyle(color: dateTextColor, fontSize: 12, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['title'],
                        style: TextStyle(color: titleColor, fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Poppins'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: iconColor),
                          const SizedBox(width: 4),
                          Text(
                            controller.formatTime(event['dateTime']),
                            style: TextStyle(color: subtitleColor, fontSize: 12, fontFamily: 'Poppins'),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isUpcoming ? Colors.white.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isUpcoming ? 'Upcoming' : 'Past',
                              style: TextStyle(
                                color: isUpcoming ? Colors.white : greyTextColor, 
                                fontSize: 10, 
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins'
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Delete Button
                Container(
                  // decoration: BoxDecoration(
                  //   color: deleteButtonBg,
                  //   borderRadius: BorderRadius.circular(8),
                  // ),
                  child: IconButton(
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline_rounded, color: deleteIconColor),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    iconSize: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class _EventFormSheet extends GetView<EventController> {
  final bool isEdit;

  const _EventFormSheet({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomPadding),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFF1F2C46), borderRadius: BorderRadius.circular(2.5)),
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              isEdit ? 'Edit Event' : 'Add New Event',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
                color: Color(0xFF1F2C46),
              ),
            ),
            const SizedBox(height: 24),
            
            // Title field
            TextField(
              controller: controller.titleController,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Title',
                hintStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.grey, fontSize: 14),
                prefixIcon: const Icon(Icons.text_fields_rounded, size: 20, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF028960)),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            
            // Description field
            TextField(
              controller: controller.descriptionController,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Description (Opsional)',
                hintStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.grey, fontSize: 14),
                prefixIcon: const Icon(Icons.description_outlined, size: 20, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF028960)),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            
            // Date & Time pickers
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _DateTimeButton(
                      icon: Icons.calendar_today_outlined,
                      label: DateFormat('EEE, dd MMM').format(controller.selectedDate.value),
                      onTap: () => controller.pickDate(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => _DateTimeButton(
                      icon: Icons.access_time_rounded,
                      label: controller.selectedTime.value.format(context),
                      onTap: () => controller.pickTime(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: controller.saveEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF028960),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  isEdit ? 'Update Event' : 'Save Event',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DateTimeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DateTimeButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFEEEEEE)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.grey),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: Color(0xFF1F2C46),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
