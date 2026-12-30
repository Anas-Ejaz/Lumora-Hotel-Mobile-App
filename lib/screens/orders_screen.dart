import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 7: ORDERS / MY BOOKINGS  (CRUD with Firebase)
// =====================================================================
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int selectedTab = 0; // 0 Upcoming, 1 Completed, 2 Cancelled
  List<Booking> allBookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  // READ: get the logged-in user's bookings from Firebase
  Future<void> loadBookings() async {
    List<Booking> list = await FirebaseService.getUserBookings();
    if (!mounted) return;
    setState(() {
      allBookings = list;
      isLoading = false;
    });
  }

  // UPDATE: cancel a booking and mark room Available again
  Future<void> cancelBooking(Booking booking) async {
    await FirebaseService.updateBookingStatus(booking.id, 'Cancelled');
    if (booking.roomId.isNotEmpty) {
      await FirebaseService.updateRoomStatus(booking.roomId, 'Available');
    }
    await loadBookings();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${booking.roomName} booking cancelled')),
    );
  }

  // DELETE: remove a completed or cancelled booking
  Future<void> deleteBooking(Booking booking) async {
    await FirebaseService.deleteBooking(booking.id);
    await loadBookings();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking removed')),
    );
  }

  // Filter bookings based on the active tab
  List<Booking> getFilteredBookings() {
    List<Booking> result = [];
    for (int i = 0; i < allBookings.length; i++) {
      Booking b = allBookings[i];
      if (selectedTab == 0 &&
          (b.status == 'Confirmed' || b.status == 'Pending')) {
        result.add(b);
      } else if (selectedTab == 1 && b.status == 'Completed') {
        result.add(b);
      } else if (selectedTab == 2 && b.status == 'Cancelled') {
        result.add(b);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    List<Booking> filtered = getFilteredBookings();

    List<Widget> cards = [];
    for (int i = 0; i < filtered.length; i++) {
      Booking b = filtered[i];
      bool isUpcoming = b.status == 'Confirmed' || b.status == 'Pending';
      cards.add(
        BookingCard(
          image: b.roomImage,
          status: b.status,
          title: b.roomName,
          bookingNumber: b.bookingNumber,
          mood: '${b.mood} mood',
          checkIn: b.checkIn,
          checkOut: b.checkOut,
          total: b.total,
          nights: '${b.nights} ${b.nights == 1 ? 'night' : 'nights'}',
          actionLabel: isUpcoming ? 'Cancel' : 'Delete',
          onCancel: () {
            if (isUpcoming) {
              cancelBooking(b);
            } else {
              deleteBooking(b);
            }
          },
        ),
      );
      cards.add(const SizedBox(height: 16));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                children: [
                  // Title
                  const Text('My Bookings',
                      style: TextStyle(
                          color: kMainText,
                          fontSize: 30,
                          fontWeight: FontWeight.bold)),
                  const Text('Track your stays and receipts',
                      style: TextStyle(color: kMuted, fontSize: 13)),
                  const SizedBox(height: 16),

                  // Tabs
                  ChipRow(
                    labels: const ['Upcoming', 'Completed', 'Cancelled'],
                    selected: selectedTab,
                    onPick: (int index) {
                      setState(() {
                        selectedTab = index;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Booking cards
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(color: kLavender),
                      ),
                    )
                  else if (cards.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No bookings in this tab yet.',
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    Column(children: cards),
                ],
              ),
            ),

            // Bottom bar (Orders is active)
            const GuestBar(activeIndex: 1),
          ],
        ),
      ),
    );
  }
}
