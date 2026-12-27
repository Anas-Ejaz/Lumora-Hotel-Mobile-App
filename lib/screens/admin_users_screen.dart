import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 10: ADMIN USERS
// =====================================================================
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController searchController = TextEditingController();
  int selectedChip = 0;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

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
                  // Title row with add-user button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Admin panel',
                              style: TextStyle(color: kMuted, fontSize: 12)),
                          Text('Manage Users',
                              style: TextStyle(
                                  color: kMainText,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.person_add_alt_1,
                        size: 52,
                        bgColor: kLavender,
                        iconColor: kDarkText,
                        iconSize: 24,
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Summary banner over a photo
                  Container(
                    height: 108,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      image: const DecorationImage(
                        image: AssetImage(img2),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(150),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const SummaryStat(
                              number: '312', label: 'Total users'),
                          Container(
                              width: 1,
                              height: 46,
                              color: Colors.white.withAlpha(40)),
                          const SummaryStat(number: '+18', label: 'This week'),
                          Container(
                              width: 1,
                              height: 46,
                              color: Colors.white.withAlpha(40)),
                          const SummaryStat(number: '3', label: 'Admins'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search
                  LumoraTextField(
                    controller: searchController,
                    hint: 'Search by name or email',
                    icon: Icons.search,
                  ),
                  const SizedBox(height: 14),

                  // Filter chips
                  ChipRow(
                    labels: const ['All', 'Guests', 'Admins'],
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 14),

                  // User rows
                  const UserRow(
                    initials: 'FN',
                    name: 'Fatima Naeem',
                    email: 'fatima.naeem@gmail.com',
                    role: 'Admin',
                    avatarColor: kLavender,
                    avatarTextColor: kDarkText,
                  ),
                  const SizedBox(height: 10),
                  const UserRow(
                    initials: 'SA',
                    name: 'Sara Ahmed',
                    email: 'sara.ahmed@example.com',
                    role: 'Guest',
                    avatarColor: kMocha,
                    avatarTextColor: kMainText,
                  ),
                  const SizedBox(height: 10),
                  const UserRow(
                    initials: 'Mk',
                    name: 'Malaika',
                    email: 'malaika@example.com',
                    role: 'Guest',
                    avatarColor: kLavender,
                    avatarTextColor: kDarkText,
                  ),
                  const SizedBox(height: 10),
                  const UserRow(
                    initials: 'ZH',
                    name: 'Zainab Hussain',
                    email: 'zainab.h@example.com',
                    role: 'Guest',
                    avatarColor: kMocha,
                    avatarTextColor: kMainText,
                  ),
                ],
              ),
            ),

            // Admin bottom bar (Users is active)
            const AdminBar(activeIndex: 2),
          ],
        ),
      ),
    );
  }
}