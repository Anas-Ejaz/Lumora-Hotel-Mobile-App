import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 6: WISHLIST
// =====================================================================
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  int selectedChip = 0;

  final List<Room> savedRooms = [
    Room(
        name: 'Royal Suite',
        details: 'King bed · 2 guests',
        price: 'Rs. 28,000',
        mood: 'Dark',
        image: img1),
    Room(
        name: 'Urban Deluxe',
        details: 'Queen bed · 2 guests',
        price: 'Rs. 16,500',
        mood: 'Natural',
        image: img2),
    Room(
        name: 'Garden Room',
        details: 'Double bed · 3 guests',
        price: 'Rs. 14,000',
        mood: 'Bright',
        image: img3),
  ];

  @override
  Widget build(BuildContext context) {
    List<Widget> cards = [];
    for (int i = 0; i < savedRooms.length; i++) {
      cards.add(
        WishlistCard(
          room: savedRooms[i],
          onRemove: () {
            setState(() {
              savedRooms.removeAt(i);
            });
          },
        ),
      );
      cards.add(const SizedBox(height: 14));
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
                        children: [
                          const Text('Wishlist',
                              style: TextStyle(
                                  color: kMainText,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold)),
                          Text('${savedRooms.length} rooms saved for later',
                              style:
                              const TextStyle(color: kMuted, fontSize: 13)),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.search,
                        size: 46,
                        bgColor: kCard,
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Filter chips
                  ChipRow(
                    labels: const ['All', 'Dark', 'Natural', 'Bright'],
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Saved room cards
                  Column(children: cards),
                ],
              ),
            ),

            // Bottom bar (Wishlist is active)
            const GuestBar(activeIndex: 2),
          ],
        ),
      ),
    );
  }
}