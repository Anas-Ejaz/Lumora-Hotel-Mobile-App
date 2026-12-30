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
  int selectedChip = 0; // 0 All, 1 Available, 2 Booked

  // The rooms come from Firebase (empty at the start)
  List<Room> rooms = [];
  // The photo of the room being added or edited (saved as text or URL)
  String pickedImage = '';

  // Controllers for the Add / Edit popup
  final TextEditingController nameController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController moodController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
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
    categoryController.dispose();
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

  // ---------- Filter rooms by search text and status chip ----------
  List<Room> getFilteredRooms() {
    String query = searchController.text.trim().toLowerCase();
    List<Room> result = [];
    for (int i = 0; i < rooms.length; i++) {
      Room r = rooms[i];
      bool statusMatch = selectedChip == 0 ||
          (selectedChip == 1 && r.status.toLowerCase() == 'available') ||
          (selectedChip == 2 && r.status.toLowerCase() == 'booked');
      bool searchMatch = query.isEmpty ||
          r.name.toLowerCase().contains(query) ||
          r.number.toLowerCase().contains(query) ||
          r.mood.toLowerCase().contains(query);
      if (statusMatch && searchMatch) {
        result.add(r);
      }
    }
    return result;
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
    imageController.text = ''; // clear URL box when gallery image is picked
  }

  // ---------- CREATE and UPDATE: popup with text boxes ----------
  // room == null  -> Add a new room
  // room != null  -> Edit that room
  void showRoomDialog(Room? room) {
    // fill the boxes (empty for Add, old values for Edit)
    nameController.text = room?.name ?? '';
    numberController.text = room?.number ?? '';
    moodController.text = room?.mood ?? 'Dark';
    categoryController.text = room?.category ?? 'Deluxe';
    priceController.text = room?.price ?? '';
    statusController.text = room?.status ?? 'Available';
    detailsController.text = room?.details ?? '';
    pickedImage = room?.image ?? '';
    imageController.text =
        (room != null && room.image.startsWith('http')) ? room.image : '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget preview = const SizedBox(height: 0);
            String previewSrc = imageController.text.trim().isNotEmpty
                ? imageController.text.trim()
                : pickedImage;
            if (previewSrc.isNotEmpty) {
              preview = Container(
                height: 120,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                      image: roomImage(previewSrc), fit: BoxFit.cover),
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
                      controller: imageController,
                      hint: 'Or paste image URL (https://...)',
                      icon: Icons.link,
                      onChanged: (_) => setDialogState(() {}),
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
                        controller: categoryController,
                        hint: 'Category (Deluxe, Suite, Family)',
                        icon: Icons.category_outlined),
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
                    if (mood.isEmpty) mood = 'Dark';
                    String category = categoryController.text.trim();
                    if (category.isEmpty) {
                      category = Room.guessCategory(nameController.text.trim());
                    }
                    String status = statusController.text.trim();
                    if (status.isEmpty) status = 'Available';

                    // Image priority: pasted URL -> gallery photo -> mood asset
                    String urlText = imageController.text.trim();
                    String finalImage = urlText.isNotEmpty
                        ? urlText
                        : (pickedImage.isNotEmpty
                            ? pickedImage
                            : Room.imageForMood(mood));

                    Room newRoom = Room(
                      id: room?.id ?? '',
                      name: nameController.text.trim(),
                      number: numberController.text.trim(),
                      mood: mood,
                      category: category,
                      price: priceController.text.trim(),
                      status: status,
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
    List<Room> filtered = getFilteredRooms();

    // Build one row for every filtered room
    List<Widget> rows = [];
    for (int i = 0; i < filtered.length; i++) {
      rows.add(
        AdminRoomRow(
          room: filtered[i],
          onEdit: () {
            showRoomDialog(filtered[i]);
          },
          onDelete: () {
            deleteRoom(filtered[i].id);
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
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),

                  // Filter chips
                  ChipRow(
                    labels: ['All · ${rooms.length}', 'Available', 'Booked'],
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 14),

                  // Room rows
                  if (rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No matching rooms found.',
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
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
