import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';
import 'room_detail_screen.dart';

// =====================================================================
// ROOM LIST SCREEN
// Opens from Room Types (Deluxe, Suite, Family, More).
// It shows a title and a list of room cards.
// =====================================================================
class RoomListScreen extends StatefulWidget {
  final String title;
  final List<Room> rooms;

  const RoomListScreen({super.key, required this.title, required this.rooms});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  Set<String> wishlistIds = {};

  @override
  void initState() {
    super.initState();
    loadWishlist();
  }

  // READ: get wishlisted room ids for heart icons
  Future<void> loadWishlist() async {
    Set<String> ids = await FirebaseService.getWishlistIds();
    if (!mounted) return;
    setState(() {
      wishlistIds = ids;
    });
  }

  // CREATE / DELETE: toggle a room in wishlist
  Future<void> toggleWishlist(Room room) async {
    bool saved = await FirebaseService.toggleWishlist(room);
    await loadWishlist();
    if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    // Make a card for every room in the list
    List<Widget> cards = [];
    for (int i = 0; i < widget.rooms.length; i++) {
      Room room = widget.rooms[i];
      bool isSaved =
          wishlistIds.contains(room.id) || wishlistIds.contains(room.name);
      cards.add(
        BigRoomCard(
          room: room,
          isWishlisted: isSaved,
          onToggleWishlist: () {
            toggleWishlist(room);
          },
          // "View Room" opens the Room detail screen
          onTap: () {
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
      cards.add(const SizedBox(height: 16));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top row: back button and title
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.chevron_left,
                    size: 46,
                    bgColor: kCard,
                    onTap: () {
                      // go back to the previous screen
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title,
                          style: const TextStyle(
                              color: kMainText,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      Text('${widget.rooms.length} rooms',
                          style: const TextStyle(color: kMuted, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            // List of rooms
            Expanded(
              child: widget.rooms.isEmpty
                  ? const Center(
                      child: Text(
                        'No rooms found in this category.',
                        style: TextStyle(color: kMuted, fontSize: 15),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                      children: cards,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
