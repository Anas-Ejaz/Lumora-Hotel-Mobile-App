import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';
import 'room_detail_screen.dart';

// =====================================================================
// SCREEN 6: WISHLIST  (CRUD with Firebase)
// =====================================================================
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  int selectedChip = 0;
  final List<String> moodFilters = ['All', 'Dark', 'Natural', 'Bright'];

  bool showSearch = false;
  final TextEditingController searchController = TextEditingController();

  List<Room> savedRooms = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWishlist();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // READ: get saved rooms from Firebase
  Future<void> loadWishlist() async {
    List<Room> list = await FirebaseService.getWishlist();
    if (!mounted) return;
    setState(() {
      savedRooms = list;
      isLoading = false;
    });
  }

  // DELETE: remove a room from Firebase wishlist
  Future<void> removeRoom(Room room) async {
    await FirebaseService.removeFromWishlist(room.id);
    await loadWishlist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${room.name} removed from Wishlist')),
    );
  }

  // Filter saved rooms by selected mood chip and search query
  List<Room> getFilteredRooms() {
    String query = searchController.text.trim().toLowerCase();
    List<Room> result = [];
    for (int i = 0; i < savedRooms.length; i++) {
      Room r = savedRooms[i];
      bool moodMatch = selectedChip == 0 ||
          r.mood.toLowerCase() == moodFilters[selectedChip].toLowerCase();
      bool searchMatch =
          query.isEmpty || r.name.toLowerCase().contains(query);
      if (moodMatch && searchMatch) {
        result.add(r);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    List<Room> filtered = getFilteredRooms();

    List<Widget> cards = [];
    for (int i = 0; i < filtered.length; i++) {
      Room room = filtered[i];
      cards.add(
        WishlistCard(
          room: room,
          onRemove: () {
            removeRoom(room);
          },
          onBook: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RoomDetailScreen(
                  roomName: room.name,
                  room: room,
                ),
              ),
            ).then((_) => loadWishlist());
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
                        icon: showSearch ? Icons.close : Icons.search,
                        size: 46,
                        bgColor: kCard,
                        onTap: () {
                          setState(() {
                            showSearch = !showSearch;
                            if (!showSearch) searchController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                  if (showSearch) ...[
                    const SizedBox(height: 12),
                    LumoraTextField(
                      controller: searchController,
                      hint: 'Search saved rooms',
                      icon: Icons.search,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Filter chips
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

                  // Saved room cards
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
                          'No saved rooms yet. Tap the heart on any room to save it!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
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
