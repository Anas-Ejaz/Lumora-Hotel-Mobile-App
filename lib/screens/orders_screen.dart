import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 7: ORDERS
// =====================================================================
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int selectedTab = 0; // 0 Upcoming, 1 Completed, 2 Cancelled

  @override
  Widget build(BuildContext context) {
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
                  const BookingCard(
                    image: img1,
                    status: 'Confirmed',
                    title: 'Royal Suite',
                    bookingNumber: 'Booking #LM-2041',
                    mood: 'Dark mood',
                    checkIn: '12 Nov, 2:00 PM',
                    checkOut: '15 Nov, 11:00 AM',
                    total: 'Rs. 84,000',
                    nights: '3 nights',
                  ),
                  const SizedBox(height: 16),
                  const BookingCard(
                    image: img2,
                    status: 'Pending',
                    title: 'Urban Deluxe',
                    bookingNumber: 'Booking #LM-2058',
                    mood: 'Natural mood',
                    checkIn: '02 Dec, 2:00 PM',
                    checkOut: '04 Dec, 11:00 AM',
                    total: 'Rs. 33,000',
                    nights: '2 nights',
                  ),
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