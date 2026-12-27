import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

import '../constants.dart';
import '../widgets.dart';
import '../firebase_service.dart';

// =====================================================================
// SCREEN 9: ADMIN ROOMS  (CRUD with Firebase)
// =====================================================================
class AdminRoomsScreen extends StatefulWidget {
  const AdminRoomsScreen({super.key});

  @override
  State<AdminRoomsScreen> createState() => _AdminRoomsScreenState();
}

class _AdminRoomsScreenState extends State<AdminRoomsScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController imageController = TextEditingController();
  int selectedChip = 0;

  // The rooms come from Firebase (empty at the start)
  List<Room> rooms = [];
  // The photo of the room being added or edited (saved as text)
  String pickedImage = '';

  // Controllers for the Add / Edit popup
  final TextEditingController nameController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController moodController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController statusController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  // Runs once when the screen opens
  @override
  void initState() {
    super.initState();
    loadRooms();
  }

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    numberController.dispose();
    moodController.dispose();
    priceController.dispose();
    statusController.dispose();
    detailsController.dispose();
    imageController.dispose();
    super.dispose();
  }

  // ---------- READ: get rooms from Firebase ----------
  Future<void> loadRooms() async {
    List<Room> list = await FirebaseService.getRooms();
    if (!mounted) return;
    setState(() {
      rooms = list;
    });
  }

  // ---------- DELETE: remove a room from Firebase ----------
  Future<void> deleteRoom(String id) async {
    await FirebaseService.deleteRoom(id);
    loadRooms(); // refresh the list
  }


  // ---------- Pick a photo from the gallery ----------
  Future<void> pickPhoto() async {
    ImagePicker picker = ImagePicker();
    XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600, // make the photo small
      imageQuality: 60,
    );
    if (file == null) return; // the user cancelled

    List<int> bytes = await file.readAsBytes();
    pickedImage = base64Encode(bytes); // photo -> text
  }


  // ---------- CREATE and UPDATE: popup with text boxes ----------
  // room == null  -> Add a new room
  // room != null  -> Edit that room
  // ---------- CREATE and UPDATE: popup with text boxes ----------
  // room == null  -> Add a new room
  // room != null  -> Edit that room
  void showRoomDialog(Room? room) {
    // fill the boxes (empty for Add, old values for Edit)
    nameController.text = room?.name ?? '';
    numberController.text = room?.number ?? '';
    moodController.text = room?.mood ?? '';
    priceController.text = room?.price ?? '';
    statusController.text = room?.status ?? '';
    detailsController.text = room?.details ?? '';
    pickedImage = room?.image ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        // StatefulBuilder lets the popup refresh after a photo is chosen
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // small preview of the chosen photo
            Widget preview = const SizedBox(height: 0);
            if (pickedImage.isNotEmpty) {
              preview = Container(
                height: 120,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                      image: roomImage(pickedImage), fit: BoxFit.cover),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: kBg,
              title: Text(
                room == null ? 'Add Room' : 'Edit Room',
                style: const TextStyle(
                    color: kMainText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    preview,

                    // Choose photo button
                    PillButton(
                      text: 'Choose photo from gallery',
                      height: 46,
                      fontSize: 14,
                      bgColor: kSoftBrown,
                      textColor: kMainText,
                      onTap: () async {
                        await pickPhoto();
                        setDialogState(() {}); // refresh the popup
                      },
                    ),
                    const SizedBox(height: 10),

                    LumoraTextField(
                        controller: nameController,
                        hint: 'Room name',
                        icon: Icons.bed_outlined),
                    const SizedBox(height: 10),
                    LumoraTextField(
                        controller: numberController,
                        hint: 'Room number (701)',
                        icon: Icons.numbers),
                    const SizedBox(height: 10),
                    LumoraTextField(
                        controller: moodController,
                        hint: 'Dark, Natural or Bright',
                        icon: Icons.wb_sunny_outlined),
                    const SizedBox(height: 10),
                    LumoraTextField(
                        controller: priceController,
                        hint: 'Price (Rs. 28,000)',
                        icon: Icons.payments_outlined),
                    const SizedBox(height: 10),
                    LumoraTextField(
                        controller: statusController,
                        hint: 'Available or Booked',
                        icon: Icons.check_circle_outline),
                    const SizedBox(height: 10),
                    LumoraTextField(
                        controller: detailsController,
                        hint: 'King bed · 2 guests · 35 m²',
                        icon: Icons.info_outline),
                  ],
                ),
              ),
              actions: [
                // Cancel button
                PillButton(
                  text: 'Cancel',
                  width: 100,
                  height: 44,
                  fontSize: 14,
                  bgColor: Colors.transparent,
                  textColor: kMainText,
                  borderColor: Colors.white.withAlpha(50),
                  onTap: () {
                    Navigator.pop(dialogContext);
                  },
                ),
                // Save button
                PillButton(
                  text: 'Save',
                  width: 100,
                  height: 44,
                  fontSize: 14,
                  onTap: () async {
                    String mood = moodController.text.trim();

                    // no gallery photo chosen -> use the mood picture
                    String finalImage = pickedImage;
                    if (finalImage.isEmpty || finalImage.startsWith('lib/')) {
                      finalImage = Room.imageForMood(mood);
                    }

                    // put the text boxes into a Room
                    Room newRoom = Room(
                      id: room?.id ?? '',
                      name: nameController.text.trim(),
                      number: numberController.text.trim(),
                      mood: mood,
                      price: priceController.text.trim(),
                      status: statusController.text.trim(),
                      details: detailsController.text.trim(),
                      image: finalImage,
                    );

                    // Add or Update in Firebase
                    if (room == null) {
                      await FirebaseService.addRoom(newRoom);
                    } else {
                      await FirebaseService.updateRoom(newRoom);
                    }

                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext); // close the popup
                    loadRooms(); // refresh the list
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Build one row for every room
    List<Widget> rows = [];
    for (int i = 0; i < rooms.length; i++) {
      rows.add(
        AdminRoomRow(
          room: rooms[i],
          onEdit: () {
            showRoomDialog(rooms[i]);
          },
          onDelete: () {
            deleteRoom(rooms[i].id);
          },
        ),
      );
      rows.add(const SizedBox(height: 12));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                children: [
                  // Title row with add button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Admin panel',
                              style: TextStyle(color: kMuted, fontSize: 12)),
                          Text('Manage Rooms',
                              style: TextStyle(
                                  color: kMainText,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.add,
                        size: 52,
                        bgColor: kLavender,
                        iconColor: kDarkText,
                        iconSize: 26,
                        onTap: () {
                          showRoomDialog(null); // Add a new room
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search
                  LumoraTextField(
                    controller: searchController,
                    hint: 'Search rooms',
                    icon: Icons.search,
                  ),
                  const SizedBox(height: 14),

                  // Filter chips
                  ChipRow(
                    labels: const ['All · 48', 'Available', 'Booked'],
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 14),

                  // Room rows
                  Column(children: rows),
                ],
              ),
            ),

            // Admin bottom bar (Rooms is active)
            const AdminBar(activeIndex: 1),
          ],
        ),
      ),
    );
  }
}