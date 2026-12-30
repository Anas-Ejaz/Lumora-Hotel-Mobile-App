import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 8: ADMIN DASHBOARD  (Live stats + Bookings CRUD with Firebase)
// =====================================================================
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Room> rooms = [];
  List<Booking> bookings = [];
  List<AppUser> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  // READ: load rooms, bookings and users from Firebase
  Future<void> loadDashboardData() async {
    List<Room> loadedRooms = await FirebaseService.getRooms();
    List<Booking> loadedBookings = await FirebaseService.getAllBookings();
    List<AppUser> loadedUsers = await FirebaseService.getUsers();

    if (!mounted) return;
    setState(() {
      rooms = loadedRooms;
      bookings = loadedBookings;
      users = loadedUsers;
      isLoading = false;
    });
  }

  // Calculate total revenue from non-cancelled bookings
  int getTotalRevenue() {
    int sum = 0;
    for (int i = 0; i < bookings.length; i++) {
      if (bookings[i].status != 'Cancelled') {
        sum += bookings[i].totalAmount;
      }
    }
    return sum;
  }

  // Calculate occupancy percentage (booked rooms / total rooms)
  int getOccupancyPercent() {
    if (rooms.isEmpty) return 0;
    int booked = 0;
    for (int i = 0; i < rooms.length; i++) {
      if (rooms[i].status.toLowerCase() == 'booked') {
        booked++;
      }
    }
    return ((booked / rooms.length) * 100).round();
  }

  // Count guest users
  int getGuestCount() {
    int count = 0;
    for (int i = 0; i < users.length; i++) {
      if (users[i].role.toLowerCase() != 'admin') {
        count++;
      }
    }
    return count;
  }

  // UPDATE / DELETE: manage a booking from Admin dashboard
  void showBookingActions(Booking booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${booking.roomName} · ${booking.userName}',
                style: const TextStyle(
                    color: kMainText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                '${booking.bookingNumber} · Status: ${booking.status}',
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PillButton(
                    text: 'Confirm',
                    width: 96,
                    height: 42,
                    fontSize: 13,
                    onTap: () async {
                      await FirebaseService.updateBookingStatus(
                          booking.id, 'Confirmed');
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      loadDashboardData();
                    },
                  ),
                  PillButton(
                    text: 'Complete',
                    width: 96,
                    height: 42,
                    fontSize: 13,
                    bgColor: kSoftBrown,
                    textColor: kMainText,
                    onTap: () async {
                      await FirebaseService.updateBookingStatus(
                          booking.id, 'Completed');
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      loadDashboardData();
                    },
                  ),
                  PillButton(
                    text: 'Cancel',
                    width: 96,
                    height: 42,
                    fontSize: 13,
                    bgColor: Colors.transparent,
                    textColor: kMainText,
                    borderColor: Colors.white.withAlpha(60),
                    onTap: () async {
                      await FirebaseService.updateBookingStatus(
                          booking.id, 'Cancelled');
                      if (!sheetContext.mounted) return;
                      Navigator.pop(sheetContext);
                      loadDashboardData();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PillButton(
                text: 'Delete Booking',
                height: 42,
                fontSize: 13,
                bgColor: Colors.transparent,
                textColor: Colors.redAccent,
                borderColor: Colors.redAccent.withAlpha(120),
                onTap: () async {
                  await FirebaseService.deleteBooking(booking.id);
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  loadDashboardData();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalRevenue = getTotalRevenue();
    int occupancy = getOccupancyPercent();
    int guestsCount = getGuestCount();

    List<Widget> recentRows = [];
    for (int i = 0; i < bookings.length; i++) {
      Booking b = bookings[i];
      recentRows.add(
        GestureDetector(
          onTap: () => showBookingActions(b),
          child: RecentBookingRow(
            image: b.roomImage,
            name: b.userName,
            info: '${b.roomName} · ${b.nights} ${b.nights == 1 ? 'night' : 'nights'} · ${b.status}',
            price: b.total,
          ),
        ),
      );
      recentRows.add(const SizedBox(height: 10));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                children: [
                  // Title row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Admin panel',
                              style: TextStyle(color: kMuted, fontSize: 12)),
                          Text('Dashboard',
                              style: TextStyle(
                                  color: kMainText,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.notifications_none,
                        size: 46,
                        bgColor: kCard,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${bookings.length} total bookings · ${rooms.length} rooms',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ----- Revenue card over a photo -----
                  Container(
                    height: 185,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      image: const DecorationImage(
                        image: AssetImage(img1),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(110),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Revenue this month',
                                  style: TextStyle(
                                      color: kMainText, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text(formatPrice(totalRevenue),
                                  style: const TextStyle(
                                      color: kMainText,
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Tag(
                                text: '${bookings.length} bookings',
                                bgColor: kLavender,
                                textColor: kDarkText,
                              ),
                            ],
                          ),

                          // Small bar chart made with Containers
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                  width: 38,
                                  height: 10,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38,
                                  height: 16,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38,
                                  height: 14,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38,
                                  height: 24,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38,
                                  height: 22,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38,
                                  height: 30,
                                  color: Colors.white.withAlpha(60)),
                              Container(
                                  width: 38, height: 38, color: kLavender),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ----- 4 stat tiles -----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatTile(
                          label: 'Total rooms',
                          value: '${rooms.length}',
                          icon: Icons.bed_outlined),
                      StatTile(
                          label: 'Bookings',
                          value: '${bookings.length}',
                          icon: Icons.description_outlined),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatTile(
                          label: 'Guests',
                          value: '$guestsCount',
                          icon: Icons.person_outline),
                      StatTile(
                          label: 'Occupancy',
                          value: '$occupancy%',
                          icon: Icons.wb_sunny_outlined,
                          highlight: true),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Recent Bookings -----
                  const SectionTitle(
                      title: 'Recent Bookings', rightText: 'Tap to manage'),
                  const SizedBox(height: 12),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(color: kLavender),
                      ),
                    )
                  else if (recentRows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'No bookings yet.',
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    Column(children: recentRows),
                ],
              ),
            ),

            // Admin bottom bar (Dashboard is active)
            const AdminBar(activeIndex: 0),
          ],
        ),
      ),
    );
  }
}
