import 'package:flutter/material.dart';
import '../firebase_service.dart';

import '../constants.dart';
import '../widgets.dart';
import 'room_detail_screen.dart';
import 'room_list_screen.dart';
import 'wishlist_screen.dart';

// =====================================================================
// SCREEN 4: HOME
// =====================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedChip = 0;

  // Rooms come from Firebase (empty at the start)
  List<Room> allRooms = [];

  // Runs once when the screen opens
  @override
  void initState() {
    super.initState();
    loadRooms();
  }

  // READ: get rooms from Firebase
  Future<void> loadRooms() async {
    List<Room> list = await FirebaseService.getRooms();
    if (!mounted) return;
    setState(() {
      allRooms = list;
    });
  }

  // Finds rooms whose name has a word, e.g. "Suite"
  List<Room> pickRooms(String word) {
    List<Room> result = [];
    for (int i = 0; i < allRooms.length; i++) {
      if (allRooms[i].name.contains(word)) {
        result.add(allRooms[i]);
      }
    }
    return result;
  }

  // Opens the Room detail screen for a room name
  void openRoomDetail(String roomName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomDetailScreen(roomName: roomName),
      ),
    );
  }

  // Opens a list screen with a title and some rooms
  void openRoomList(String title, List<Room> rooms) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomListScreen(title: title, rooms: rooms),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> roomCards = [];
    for (int i = 0; i < allRooms.length; i++) {
      roomCards.add(
        BigRoomCard(
          room: allRooms[i],
          // "View Room" button opens the Room detail screen
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    RoomDetailScreen(roomName: allRooms[i].name),
              ),
            );
          },
        ),
      );
      roomCards.add(const SizedBox(height: 16));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                children: [
                  // ----- Greeting row -----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: kLavender,
                              borderRadius: BorderRadius.circular(23),
                            ),
                            child: const Text('AK',
                                style: TextStyle(
                                    color: kDarkText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Welcome back,',
                                  style: TextStyle(
                                      color: kMainText, fontSize: 12)),
                              Text('Fatima Naeem',
                                  style: TextStyle(
                                      color: kMainText,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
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
                  const SizedBox(height: 18),

                  // ----- Upcoming stay card + small Natural photo card -----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 210,
                        height: 112,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kLavender,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Upcoming stay',
                                style: TextStyle(
                                    color: Color(0xFF5E5566), fontSize: 12)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text('Royal Suite',
                                        style: TextStyle(
                                            color: kDarkText,
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold)),
                                    SizedBox(height: 2),
                                    Text('12 – 15 Nov · 3 nights',
                                        style: TextStyle(
                                            color: Color(0xFF5E5566),
                                            fontSize: 12)),
                                  ],
                                ),
                                Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: kDarkText,
                                    borderRadius: BorderRadius.circular(19),
                                  ),
                                  child: const Icon(Icons.arrow_forward,
                                      color: Colors.white, size: 18),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const PhotoCard(
                        image: img2,
                        width: 98,
                        height: 112,
                        radius: 24,
                        title: 'Natural',
                        subtitle: 'Room mood',
                        titleSize: 13,
                        subtitleSize: 10,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Room Types -----
                  const SectionTitle(title: 'Room Types', rightText: 'See All'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Deluxe -> shows Urban Deluxe and Garden Room
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('Deluxe Rooms', pickRooms('Deluxe'));
                        },
                        child: const RoomTypeTile(
                            icon: Icons.bed_outlined, label: 'Deluxe'),
                      ),
                      // Suite -> shows Royal Suite and Family Suite
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('Suites', pickRooms('Suite'));
                        },
                        child: const RoomTypeTile(
                            icon: Icons.business, label: 'Suite'),
                      ),
                      // Family -> shows Family Suite
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('Family Rooms', pickRooms('Family'));
                        },
                        child: const RoomTypeTile(
                            icon: Icons.people_outline, label: 'Family'),
                      ),
                      // More -> shows all rooms
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('All Room Types', allRooms);
                        },
                        child: const RoomTypeTile(
                            icon: Icons.add, label: 'More', hasBorder: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Quick Tools -----
                  const Text('Quick Tools',
                      style: TextStyle(
                          color: kMainText,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Room Mood -> Room detail screen (it has the mood cards)
                      TapArea(
                        radius: 22,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RoomDetailScreen(),
                            ),
                          );
                        },
                        child: const QuickToolCard(
                          image: img1,
                          title: 'Room Mood',
                          subtitle: 'Pick dark, warm or bright',
                        ),
                      ),
                      // Wishlist -> Wishlist screen
                      TapArea(
                        radius: 22,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WishlistScreen(),
                            ),
                          );
                        },
                        child: const QuickToolCard(
                          image: img3,
                          title: 'Wishlist',
                          subtitle: 'Rooms you saved for later',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Popular Rooms -----
                  const SectionTitle(
                      title: 'Popular Rooms', rightText: 'See All'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TapArea(
                        radius: 20,
                        onTap: () {
                          openRoomDetail('Royal Suite');
                        },
                        child: const PhotoCard(
                          image: img1,
                          width: 100,
                          height: 122,
                          radius: 20,
                          title: 'Royal Suite',
                          subtitle: 'Rs. 28,000',
                          titleSize: 11.5,
                          subtitleSize: 10,
                        ),
                      ),
                      TapArea(
                        radius: 20,
                        onTap: () {
                          openRoomDetail('Urban Deluxe');
                        },
                        child: const PhotoCard(
                          image: img2,
                          width: 100,
                          height: 122,
                          radius: 20,
                          title: 'Urban Deluxe',
                          subtitle: 'Rs. 16,500',
                          titleSize: 11.5,
                          subtitleSize: 10,
                        ),
                      ),
                      TapArea(
                        radius: 20,
                        onTap: () {
                          openRoomDetail('Garden Room');
                        },
                        child: const PhotoCard(
                          image: img3,
                          width: 100,
                          height: 122,
                          radius: 20,
                          title: 'Garden Room',
                          subtitle: 'Rs. 14,000',
                          titleSize: 11.5,
                          subtitleSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- All Rooms + filter chips -----
                  const SectionTitle(
                      title: 'All Rooms', rightText: '24 available'),
                  const SizedBox(height: 12),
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

                  // ----- Big room cards -----
                  Column(children: roomCards),
                ],
              ),
            ),

            // Bottom bar (Home is active)
            const GuestBar(activeIndex: 0),
          ],
        ),
      ),
    );
  }
}