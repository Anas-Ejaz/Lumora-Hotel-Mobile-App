import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';
import 'room_detail_screen.dart';

// =====================================================================
// ROOM LIST SCREEN
// Opens from Room Types (Deluxe, Suite, Family, More).
// It shows a title and a list of room cards.
// =====================================================================
class RoomListScreen extends StatelessWidget {
  final String title;
  final List<Room> rooms;

  const RoomListScreen({super.key, required this.title, required this.rooms});

  @override
  Widget build(BuildContext context) {
    // Make a card for every room in the list
    List<Widget> cards = [];
    for (int i = 0; i < rooms.length; i++) {
      cards.add(
        BigRoomCard(
          room: rooms[i],
          // "View Room" opens the Room detail screen
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RoomDetailScreen(roomName: rooms[i].name),
              ),
            );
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
                      Text(title,
                          style: const TextStyle(
                              color: kMainText,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      Text('${rooms.length} rooms',
                          style: const TextStyle(color: kMuted, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            // List of rooms
            Expanded(
              child: ListView(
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