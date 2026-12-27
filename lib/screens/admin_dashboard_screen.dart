import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 8: ADMIN DASHBOARD
// =====================================================================
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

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
                        onTap: () {},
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
                              const Text('Rs. 1,284,000',
                                  style: TextStyle(
                                      color: kMainText,
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Tag(
                                text: '+12% vs last month',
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
                    children: const [
                      StatTile(
                          label: 'Total rooms',
                          value: '48',
                          icon: Icons.bed_outlined),
                      StatTile(
                          label: 'Bookings',
                          value: '126',
                          icon: Icons.description_outlined),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      StatTile(
                          label: 'Guests',
                          value: '312',
                          icon: Icons.person_outline),
                      StatTile(
                          label: 'Occupancy',
                          value: '82%',
                          icon: Icons.wb_sunny_outlined,
                          highlight: true),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Recent Bookings -----
                  const SectionTitle(
                      title: 'Recent Bookings', rightText: 'See All'),
                  const SizedBox(height: 12),
                  const RecentBookingRow(
                    image: img1,
                    name: 'Fatima Naeem',
                    info: 'Royal Suite · 3 nights',
                    price: 'Rs. 84,000',
                  ),
                  const SizedBox(height: 10),
                  const RecentBookingRow(
                    image: img2,
                    name: 'Sara Ahmed',
                    info: 'Urban Deluxe · 2 nights',
                    price: 'Rs. 33,000',
                  ),
                  const SizedBox(height: 10),
                  const RecentBookingRow(
                    image: img3,
                    name: 'Malaika',
                    info: 'Garden Room · 1 night',
                    price: 'Rs. 14,000',
                  ),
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