import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';
import 'orders_screen.dart';

// =====================================================================
// SCREEN 5: ROOM DETAIL
// =====================================================================
class RoomDetailScreen extends StatefulWidget {
  final String roomName;
  final Room? room;

  const RoomDetailScreen({
    super.key,
    this.roomName = 'Royal Suite',
    this.room,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  int selectedMood = 0; // 0 Dark, 1 Natural, 2 Bright
  int selectedTab = 0; // 0 Lighting, 1 Amenities, 2 Reviews
  int level = 7; // brightness level from 1 to 10
  bool lightOn = true; // power button

  Room? currentRoom;
  bool isWishlisted = false;
  bool isBooking = false;
  List<RoomReview> reviews = [];

  // Stay dates (user can edit them)
  DateTime checkInDate = DateTime.now().add(const Duration(days: 1));
  DateTime checkOutDate = DateTime.now().add(const Duration(days: 4));

  // Mood data
  final List<String> moodImages = [img1, img2, img3];
  final List<String> moodNames = ['Dark', 'Natural', 'Bright'];
  final List<String> moodTexts = ['Cozy & calm', 'Balanced', 'Fresh & airy'];

  final TextEditingController reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentRoom = widget.room;
    if (currentRoom != null) {
      int idx = moodNames.indexOf(currentRoom!.mood);
      if (idx >= 0) selectedMood = idx;
    }
    loadRoomDetails();
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  // READ: refresh latest room data from Firebase, wishlist status & reviews
  Future<void> loadRoomDetails() async {
    Room? r = currentRoom;
    if (r != null && r.id.isNotEmpty) {
      r = await FirebaseService.getRoomById(r.id) ?? r;
    } else {
      r ??= await FirebaseService.getRoomByName(widget.roomName);
    }

    String lookupName = r?.name ?? widget.roomName;
    String lookupKey = (r != null && r.id.isNotEmpty) ? r.id : lookupName;
    bool saved = await FirebaseService.isRoomInWishlist(lookupKey);
    List<RoomReview> loadedReviews =
        await FirebaseService.getRoomReviews(lookupName);

    if (!mounted) return;
    setState(() {
      currentRoom = r;
      if (r != null) {
        int idx = moodNames.indexOf(r.mood);
        if (idx >= 0) selectedMood = idx;
      }
      isWishlisted = saved;
      reviews = loadedReviews;
    });
  }

  // CREATE / DELETE: toggle wishlist
  Future<void> toggleWishlist() async {
    Room r = currentRoom ??
        Room(
          name: widget.roomName,
          price: 'Rs. 28,000',
          mood: moodNames[selectedMood],
          image: moodImages[selectedMood],
          details: 'King bed · 2 guests',
          status: 'Available',
        );
    bool saved = await FirebaseService.toggleWishlist(r);
    if (!mounted) return;
    setState(() {
      isWishlisted = saved;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? '${r.name} saved to Wishlist'
              : '${r.name} removed from Wishlist',
        ),
      ),
    );
  }

  // Format DateTime like "12 Nov"
  String formatShortDate(DateTime d) {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  // Number of nights between check-in and check-out
  int getNights() {
    int diff = checkOutDate.difference(checkInDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  // Price per night parsed from room.price
  int getPricePerNight() {
    if (currentRoom != null) {
      int p = parsePrice(currentRoom!.price);
      if (p > 0) return p;
    }
    return 28000;
  }

  // Pick check-in & check-out dates
  Future<void> pickStayDates() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: checkInDate, end: checkOutDate),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: kLavender,
              onPrimary: kDarkText,
              surface: kCard,
              onSurface: kMainText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        checkInDate = picked.start;
        checkOutDate = picked.end.isAfter(picked.start)
            ? picked.end
            : picked.start.add(const Duration(days: 1));
      });
    }
  }

  // CREATE: book this room in Firebase
  Future<void> bookNow() async {
    if (currentRoom?.status.toLowerCase() == 'booked') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('This room is already booked. Choose another room.')),
      );
      return;
    }

    String uid = FirebaseService.getCurrentUserId();
    if (uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to book a room.')),
      );
      return;
    }

    setState(() {
      isBooking = true;
    });

    try {
      AppUser? user = await FirebaseService.getCurrentUser();
      String roomName = currentRoom?.name ?? widget.roomName;
      String roomImg = currentRoom?.image ?? moodImages[selectedMood];
      int nights = getNights();
      int totalAmount = getPricePerNight() * nights;
      String code = (DateTime.now().millisecondsSinceEpoch % 9000 + 1000)
          .toString();

      Booking newBooking = Booking(
        bookingNumber: 'Booking #LM-$code',
        userId: uid,
        userName: user?.name ?? 'Guest',
        roomId: currentRoom?.id ?? '',
        roomName: roomName,
        roomImage: roomImg,
        mood: moodNames[selectedMood],
        brightness: level,
        checkIn: '${formatShortDate(checkInDate)}, 2:00 PM',
        checkOut: '${formatShortDate(checkOutDate)}, 11:00 AM',
        nights: nights,
        totalAmount: totalAmount,
        total: formatPrice(totalAmount),
        status: 'Confirmed',
        createdAt: DateTime.now().toIso8601String(),
      );

      await FirebaseService.addBooking(newBooking);
      if (currentRoom != null && currentRoom!.id.isNotEmpty) {
        await FirebaseService.updateRoomStatus(currentRoom!.id, 'Booked');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$roomName booked successfully!')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OrdersScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not book room: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  // CREATE: popup to add a review for this room
  void showAddReviewDialog() {
    int selectedRating = 5;
    reviewController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            List<Widget> stars = [];
            for (int i = 1; i <= 5; i++) {
              stars.add(
                GestureDetector(
                  onTap: () {
                    setDialogState(() {
                      selectedRating = i;
                    });
                  },
                  child: Icon(
                    i <= selectedRating ? Icons.star : Icons.star_border,
                    color: kLavender,
                    size: 30,
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: kBg,
              title: const Text(
                'Write a Review',
                style: TextStyle(
                    color: kMainText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: stars,
                  ),
                  const SizedBox(height: 12),
                  LumoraTextField(
                    controller: reviewController,
                    hint: 'Share your experience...',
                    icon: Icons.comment_outlined,
                  ),
                ],
              ),
              actions: [
                PillButton(
                  text: 'Cancel',
                  width: 95,
                  height: 42,
                  fontSize: 13,
                  bgColor: Colors.transparent,
                  textColor: kMainText,
                  borderColor: Colors.white.withAlpha(50),
                  onTap: () => Navigator.pop(dialogContext),
                ),
                PillButton(
                  text: 'Post',
                  width: 95,
                  height: 42,
                  fontSize: 13,
                  onTap: () async {
                    String comment = reviewController.text.trim();
                    if (comment.isEmpty) return;

                    AppUser? user = await FirebaseService.getCurrentUser();
                    RoomReview rev = RoomReview(
                      roomName: currentRoom?.name ?? widget.roomName,
                      userId: FirebaseService.getCurrentUserId(),
                      userName: user?.name ?? 'Guest',
                      rating: selectedRating,
                      comment: comment,
                      createdAt: DateTime.now().toIso8601String(),
                    );
                    await FirebaseService.addReview(rev);
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    loadRoomDetails();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // DELETE: remove a review
  Future<void> deleteReview(String id) async {
    await FirebaseService.deleteReview(id);
    loadRoomDetails();
  }

  // Show room quick details when tapping "..."
  void showRoomInfo() {
    Room? r = currentRoom;
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r?.name ?? widget.roomName,
                style: const TextStyle(
                    color: kMainText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (r != null && r.number.isNotEmpty)
                Text('Room number: ${r.number}',
                    style: const TextStyle(color: kMuted, fontSize: 14)),
              if (r != null && r.details.isNotEmpty)
                Text('Details: ${r.details}',
                    style: const TextStyle(color: kMuted, fontSize: 14)),
              Text('Status: ${r?.status ?? 'Available'}',
                  style: const TextStyle(color: kMuted, fontSize: 14)),
              Text('Price per night: ${formatPrice(getPricePerNight())}',
                  style: const TextStyle(
                      color: kLavender,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }

  // Build the small bars of the brightness control
  List<Widget> makeBars() {
    List<Widget> bars = [];
    for (int i = 1; i <= 10; i++) {
      Color barColor = Colors.white.withAlpha(50);
      double barHeight = 4;
      double barWidth = 16;

      if (lightOn == true && i < level) {
        barColor = kLavender;
      }
      if (i == level) {
        barColor = lightOn ? kLavender : kMuted;
        barHeight = 22;
        barWidth = 22;
      }

      bars.add(
        Container(
          width: barWidth,
          height: barHeight,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      );
    }
    return bars;
  }

  @override
  Widget build(BuildContext context) {
    String headerImage =
        currentRoom != null && moodNames[selectedMood] == currentRoom!.mood
            ? currentRoom!.image
            : moodImages[selectedMood];
    int nights = getNights();
    int totalAmount = getPricePerNight() * nights;
    String uid = FirebaseService.getCurrentUserId();
    bool isRoomBooked = currentRoom?.status.toLowerCase() == 'booked';

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- Big photo header -----
          Container(
            height: 430,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: roomImage(headerImage),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row: back, heart, more
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundIconButton(
                          icon: Icons.chevron_left,
                          size: 44,
                          bgColor: Colors.black.withAlpha(110),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                        Row(
                          children: [
                            RoundIconButton(
                              icon: isWishlisted
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              iconColor: isWishlisted ? kLavender : kMainText,
                              size: 44,
                              bgColor: Colors.black.withAlpha(110),
                              onTap: toggleWishlist,
                            ),
                            const SizedBox(width: 10),
                            RoundIconButton(
                              icon: Icons.more_horiz,
                              size: 44,
                              bgColor: Colors.black.withAlpha(110),
                              onTap: showRoomInfo,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Bottom part: title, power button, brightness control
                  Container(
                    width: double.infinity,
                    color: Colors.black.withAlpha(100),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(currentRoom?.name ?? widget.roomName,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 30,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const SizedBox(
                          width: 260,
                          child: Text(
                            'Choose the perfect lighting mood for your stay.',
                            style: TextStyle(color: kOverPhoto, fontSize: 14),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Power button
                        RoundIconButton(
                          icon: Icons.power_settings_new,
                          size: 46,
                          radius: 14,
                          bgColor: lightOn ? kLavender : kCard,
                          iconColor: lightOn ? kDarkText : kMainText,
                          onTap: () {
                            setState(() {
                              lightOn = !lightOn;
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        // Brightness control: minus, bars, plus
                        Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(110),
                            borderRadius: BorderRadius.circular(27),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RoundIconButton(
                                icon: Icons.brightness_low,
                                size: 34,
                                bgColor: Colors.transparent,
                                iconColor: kOverPhoto,
                                onTap: () {
                                  setState(() {
                                    if (level > 1) {
                                      level = level - 1;
                                    }
                                  });
                                },
                              ),
                              Row(children: makeBars()),
                              RoundIconButton(
                                icon: Icons.brightness_high,
                                size: 34,
                                bgColor: Colors.transparent,
                                iconColor: kOverPhoto,
                                onTap: () {
                                  setState(() {
                                    if (level < 10) {
                                      level = level + 1;
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ----- Tabs -----
                ChipRow(
                  labels: const ['Lighting', 'Amenities', 'Reviews'],
                  selected: selectedTab,
                  onPick: (int index) {
                    setState(() {
                      selectedTab = index;
                    });
                  },
                ),
                const SizedBox(height: 14),

                // ----- Tab content -----
                if (selectedTab == 0) ...[
                  // 3 mood cards
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MoodCard(
                        image: img1,
                        name: moodNames[0],
                        text: moodTexts[0],
                        selected: selectedMood == 0,
                        onPick: () {
                          setState(() {
                            selectedMood = 0;
                          });
                        },
                      ),
                      MoodCard(
                        image: img2,
                        name: moodNames[1],
                        text: moodTexts[1],
                        selected: selectedMood == 1,
                        onPick: () {
                          setState(() {
                            selectedMood = 1;
                          });
                        },
                      ),
                      MoodCard(
                        image: img3,
                        name: moodNames[2],
                        text: moodTexts[2],
                        selected: selectedMood == 2,
                        onPick: () {
                          setState(() {
                            selectedMood = 2;
                          });
                        },
                      ),
                    ],
                  ),
                ] else if (selectedTab == 1) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withAlpha(20)),
                    ),
                    child: Column(
                      children: const [
                        _AmenityRow(icon: Icons.wifi, label: 'High-speed Free Wi-Fi'),
                        SizedBox(height: 12),
                        _AmenityRow(icon: Icons.wb_sunny_outlined, label: 'Smart Mood Lighting'),
                        SizedBox(height: 12),
                        _AmenityRow(icon: Icons.room_service_outlined, label: '24/7 Room Service'),
                        SizedBox(height: 12),
                        _AmenityRow(icon: Icons.local_cafe_outlined, label: 'Coffee Bar & Mini Fridge'),
                        SizedBox(height: 12),
                        _AmenityRow(icon: Icons.ac_unit, label: 'Climate Control AC'),
                      ],
                    ),
                  ),
                ] else ...[
                  // Reviews tab with CRUD (Read, Create, Delete)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${reviews.length} Reviews',
                        style: const TextStyle(
                            color: kMainText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      PillButton(
                        text: 'Add Review',
                        width: 110,
                        height: 36,
                        fontSize: 12,
                        bgColor: kSoftBrown,
                        textColor: kMainText,
                        onTap: showAddReviewDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (reviews.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kCard,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        'No reviews yet. Be the first to review!',
                        style: TextStyle(color: kMuted, fontSize: 13),
                      ),
                    )
                  else
                    Column(
                      children: reviews.map((rev) {
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: kCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withAlpha(15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(rev.userName,
                                      style: const TextStyle(
                                          color: kMainText,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  Row(
                                    children: [
                                      Text('★ ${rev.rating}/5',
                                          style: const TextStyle(
                                              color: kLavender, fontSize: 12)),
                                      if (rev.userId == uid && uid.isNotEmpty)
                                        GestureDetector(
                                          onTap: () => deleteReview(rev.id),
                                          child: const Padding(
                                            padding: EdgeInsets.only(left: 8),
                                            child: Icon(Icons.delete_outline,
                                                color: kMuted, size: 18),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(rev.comment,
                                  style: const TextStyle(
                                      color: kMuted, fontSize: 13)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
                const SizedBox(height: 14),

                // ----- Your Stay card -----
                GestureDetector(
                  onTap: pickStayDates,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withAlpha(20)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text('Your Stay',
                                style: TextStyle(
                                    color: kMainText,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold)),
                            Icon(Icons.edit_outlined,
                                color: kMainText, size: 18),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Check-in',
                                    style:
                                        TextStyle(color: kMuted, fontSize: 12)),
                                const SizedBox(height: 2),
                                Text('${formatShortDate(checkInDate)} · 2:00 PM',
                                    style: const TextStyle(
                                        color: kMainText,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Container(
                                width: 1,
                                height: 38,
                                color: Colors.white.withAlpha(30)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Check-out',
                                    style:
                                        TextStyle(color: kMuted, fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(
                                    '${formatShortDate(checkOutDate)} · 11:00 AM',
                                    style: const TextStyle(
                                        color: kMainText,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ----- Total and Book Now -----
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total · $nights nights',
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(formatPrice(totalAmount),
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    PillButton(
                      text: isRoomBooked
                          ? 'Already Booked'
                          : (isBooking ? 'Booking...' : 'Book Now'),
                      width: 150,
                      height: 54,
                      fontSize: isRoomBooked ? 14 : 16,
                      bgColor: isRoomBooked ? kSoftBrown : kLavender,
                      textColor: isRoomBooked ? kMuted : kDarkText,
                      onTap: () {
                        if (!isBooking) bookNow();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenityRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AmenityRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: kLavender, size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: kMainText, fontSize: 14)),
      ],
    );
  }
}
