import 'package:flutter/material.dart';
import '../firebase_service.dart';

import '../constants.dart';
import '../widgets.dart';
import 'orders_screen.dart';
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
  final List<String> moodFilters = ['All', 'Dark', 'Natural', 'Bright'];

  // All live data loaded from Firebase
  AppUser? currentUser;
  List<Room> allRooms = [];
  List<Booking> userBookings = [];
  Set<String> wishlistIds = {};
  bool isLoading = true;

  // Runs once when the screen opens
  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  // READ: load logged-in user, rooms, bookings and wishlist from Firebase
  Future<void> loadHomeData() async {
    AppUser? user = await FirebaseService.getCurrentUser();
    List<Room> rooms = await FirebaseService.getRooms();
    List<Booking> bookings = await FirebaseService.getUserBookings();
    Set<String> savedIds = await FirebaseService.getWishlistIds();

    if (!mounted) return;
    setState(() {
      currentUser = user;
      allRooms = rooms;
      userBookings = bookings;
      wishlistIds = savedIds;
      isLoading = false;
    });
  }

  // CREATE / DELETE: toggle a room in the logged-in user's wishlist
  Future<void> toggleWishlist(Room room) async {
    bool saved = await FirebaseService.toggleWishlist(room);
    Set<String> updatedIds = await FirebaseService.getWishlistIds();
    if (!mounted) return;
    setState(() {
      wishlistIds = updatedIds;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? '${room.name} saved to Wishlist'
              : '${room.name} removed from Wishlist',
        ),
      ),
    );
  }

  // Filter rooms by selected mood chip
  List<Room> getFilteredRooms() {
    if (selectedChip == 0) return allRooms;
    String chosenMood = moodFilters[selectedChip];
    List<Room> result = [];
    for (int i = 0; i < allRooms.length; i++) {
      if (allRooms[i].mood.toLowerCase() == chosenMood.toLowerCase()) {
        result.add(allRooms[i]);
      }
    }
    return result;
  }

  // Finds rooms matching a backend category (Deluxe, Suite, Family, Penthouse)
  List<Room> pickRooms(String category) {
    List<Room> result = [];
    for (int i = 0; i < allRooms.length; i++) {
      if (allRooms[i].category.toLowerCase() == category.toLowerCase()) {
        result.add(allRooms[i]);
      }
    }
    return result;
  }

  // Get the user's latest active booking (Confirmed or Pending)
  Booking? getUpcomingBooking() {
    for (int i = 0; i < userBookings.length; i++) {
      String st = userBookings[i].status;
      if (st == 'Confirmed' || st == 'Pending') {
        return userBookings[i];
      }
    }
    return null;
  }

  // Count how many rooms are currently Available
  int getAvailableCount() {
    int count = 0;
    for (int i = 0; i < allRooms.length; i++) {
      if (allRooms[i].status.toLowerCase() == 'available') {
        count++;
      }
    }
    return count;
  }

  // Opens the Room detail screen for a room
  void openRoomDetail(Room room) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomDetailScreen(
          roomName: room.name,
          room: room,
        ),
      ),
    ).then((_) => loadHomeData());
  }

  // Opens a list screen with a title and some rooms
  void openRoomList(String title, List<Room> rooms) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomListScreen(title: title, rooms: rooms),
      ),
    ).then((_) => loadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    String userName = currentUser?.name ?? 'Guest';
    String userInitials = currentUser?.initials ?? 'G';
    Booking? upcoming = getUpcomingBooking();
    int availableCount = getAvailableCount();
    List<Room> filteredRooms = getFilteredRooms();

    // Build room cards for "All Rooms"
    List<Widget> roomCards = [];
    for (int i = 0; i < filteredRooms.length; i++) {
      Room room = filteredRooms[i];
      bool isSaved =
          wishlistIds.contains(room.id) || wishlistIds.contains(room.name);
      roomCards.add(
        BigRoomCard(
          room: room,
          isWishlisted: isSaved,
          onToggleWishlist: () {
            toggleWishlist(room);
          },
          // "View Room" button opens the Room detail screen
          onTap: () {
            openRoomDetail(room);
          },
        ),
      );
      roomCards.add(const SizedBox(height: 16));
    }

    // Build up to 3 Popular Rooms from Firebase
    List<Widget> popularCards = [];
    int popCount = allRooms.length < 3 ? allRooms.length : 3;
    for (int i = 0; i < popCount; i++) {
      Room r = allRooms[i];
      popularCards.add(
        TapArea(
          radius: 20,
          onTap: () {
            openRoomDetail(r);
          },
          child: PhotoCard(
            image: r.image,
            width: 100,
            height: 122,
            radius: 20,
            title: r.name,
            subtitle: r.price,
            titleSize: 11.5,
            subtitleSize: 10,
          ),
        ),
      );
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
                          GestureDetector(
                            onTap: () {
                              showProfileSheet(context);
                            },
                            child: Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: kLavender,
                                borderRadius: BorderRadius.circular(23),
                              ),
                              child: Text(userInitials,
                                  style: const TextStyle(
                                      color: kDarkText,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Welcome back,',
                                  style: TextStyle(
                                      color: kMainText, fontSize: 12)),
                              Text(userName,
                                  style: const TextStyle(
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
                        onTap: () {
                          String msg = upcoming != null
                              ? 'Your stay at ${upcoming.roomName} is ${upcoming.status}.'
                              : 'No new notifications right now.';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ----- Upcoming stay card + small Natural photo card -----
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TapArea(
                        radius: 26,
                        onTap: () {
                          if (upcoming != null) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OrdersScreen(),
                              ),
                            );
                          } else {
                            openRoomList('All Rooms', allRooms);
                          }
                        },
                        child: Container(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            upcoming != null
                                                ? upcoming.roomName
                                                : 'No stay yet',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: kDarkText,
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 2),
                                        Text(
                                            upcoming != null
                                                ? '${upcoming.checkIn.split(',').first} · ${upcoming.nights} nights'
                                                : 'Book your first room',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: Color(0xFF5E5566),
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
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
                      ),
                      TapArea(
                        radius: 24,
                        onTap: () {
                          setState(() {
                            selectedChip = 2; // Natural mood filter
                          });
                        },
                        child: const PhotoCard(
                          image: img2,
                          width: 98,
                          height: 112,
                          radius: 24,
                          title: 'Natural',
                          subtitle: 'Room mood',
                          titleSize: 13,
                          subtitleSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ----- Room Types -----
                  GestureDetector(
                    onTap: () {
                      openRoomList('All Room Types', allRooms);
                    },
                    child: const SectionTitle(
                        title: 'Room Types', rightText: 'See All'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Deluxe
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('Deluxe Rooms', pickRooms('Deluxe'));
                        },
                        child: const RoomTypeTile(
                            icon: Icons.bed_outlined, label: 'Deluxe'),
                      ),
                      // Suite
                      TapArea(
                        radius: 18,
                        onTap: () {
                          openRoomList('Suites', pickRooms('Suite'));
                        },
                        child: const RoomTypeTile(
                            icon: Icons.business, label: 'Suite'),
                      ),
                      // Family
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
                      // Room Mood -> Room detail screen
                      TapArea(
                        radius: 22,
                        onTap: () {
                          if (allRooms.isNotEmpty) {
                            openRoomDetail(allRooms.first);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RoomDetailScreen(),
                              ),
                            );
                          }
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
                          ).then((_) => loadHomeData());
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
                  GestureDetector(
                    onTap: () {
                      openRoomList('Popular Rooms', allRooms);
                    },
                    child: const SectionTitle(
                        title: 'Popular Rooms', rightText: 'See All'),
                  ),
                  const SizedBox(height: 12),
                  if (popularCards.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: popularCards,
                    ),
                  const SizedBox(height: 22),

                  // ----- All Rooms + filter chips -----
                  SectionTitle(
                      title: 'All Rooms',
                      rightText: '$availableCount available'),
                  const SizedBox(height: 12),
                  ChipRow(
                    labels: moodFilters,
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // ----- Big room cards -----
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(color: kLavender),
                      ),
                    )
                  else if (roomCards.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No rooms match this mood yet.',
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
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
