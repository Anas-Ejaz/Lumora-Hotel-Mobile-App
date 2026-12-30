// [NOTE: Leftover / Unchanged parts of widgets.dart remain exactly the same as your code, except PhotoHeader which now hooks up the back chevron button.]
import 'firebase_service.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_rooms_screen.dart';
import 'screens/admin_users_screen.dart';


// ---------- Room data (a simple box that holds the info of one room) ----------
class Room {
  final String id; // Firestore document id
  final String name;
  final String details;
  final String price;
  final String mood;
  final String category; // Deluxe, Suite, Family, Penthouse
  final String image;
  final String number;
  final String status;

  Room({
    this.id = '',
    required this.name,
    required this.price,
    required this.mood,
    this.category = '',
    required this.image,
    this.details = '',
    this.number = '',
    this.status = '',
  });

  // Pick a default category from the room name if none is saved yet
  static String guessCategory(String name) {
    String lower = name.toLowerCase();
    if (lower.contains('family')) return 'Family';
    if (lower.contains('penthouse')) return 'Penthouse';
    if (lower.contains('suite')) return 'Suite';
    return 'Deluxe';
  }

  // Room -> Map (to save in Firestore)
  Map<String, dynamic> toMap() {
    String finalCategory = category.isNotEmpty ? category : guessCategory(name);
    return {
      'name': name,
      'details': details,
      'price': price,
      'mood': mood,
      'category': finalCategory,
      'image': image,
      'number': number,
      'status': status,
    };
  }

  // Map -> Room (to read from Firestore)
  factory Room.fromMap(String id, Map<String, dynamic> data) {
    String roomName = data['name'] ?? '';
    String savedCategory = data['category'] ?? '';
    return Room(
      id: id,
      name: roomName,
      details: data['details'] ?? '',
      price: data['price'] ?? '',
      mood: data['mood'] ?? 'Dark',
      category:
          savedCategory.isNotEmpty ? savedCategory : guessCategory(roomName),
      image: data['image'] ?? img1,
      number: data['number'] ?? '',
      status: data['status'] ?? 'Available',
    );
  }

  // Dark = img1, Natural = img2, Bright = img3
  static String imageForMood(String mood) {
    if (mood == 'Natural') return img2;
    if (mood == 'Bright') return img3;
    return img1;
  }
}

// ---------- User data ----------
class AppUser {
  final String id; // Firestore document id (or Firebase Auth uid)
  final String name;
  final String email;
  final String phone;
  final String role; // "admin" or "user"
  final String createdAt;

  AppUser({
    this.id = '',
    required this.name,
    required this.email,
    this.phone = '',
    this.role = 'user',
    this.createdAt = '',
  });

  // AppUser -> Map (to save in Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'createdAt': createdAt,
    };
  }

  // Map -> AppUser (to read from Firestore)
  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'user',
      createdAt: data['createdAt'] ?? '',
    );
  }

  // First two letters of name, e.g. "Fatima Naeem" -> "FN"
  String get initials {
    List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) {
      return parts[0].length >= 2
          ? parts[0].substring(0, 2).toUpperCase()
          : parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

// ---------- Booking data ----------
class Booking {
  final String id; // Firestore document id
  final String bookingNumber; // e.g. "Booking #LM-2041"
  final String userId;
  final String userName;
  final String roomId;
  final String roomName;
  final String roomImage;
  final String mood;
  final int brightness;
  final String checkIn;
  final String checkOut;
  final int nights;
  final int totalAmount;
  final String total; // formatted e.g. "Rs. 84,000"
  final String status; // "Confirmed", "Pending", "Completed", "Cancelled"
  final String createdAt;

  Booking({
    this.id = '',
    required this.bookingNumber,
    required this.userId,
    required this.userName,
    this.roomId = '',
    required this.roomName,
    required this.roomImage,
    required this.mood,
    this.brightness = 7,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.totalAmount,
    required this.total,
    this.status = 'Confirmed',
    this.createdAt = '',
  });

  // Booking -> Map (to save in Firestore)
  Map<String, dynamic> toMap() {
    return {
      'bookingNumber': bookingNumber,
      'userId': userId,
      'userName': userName,
      'roomId': roomId,
      'roomName': roomName,
      'roomImage': roomImage,
      'mood': mood,
      'brightness': brightness,
      'checkIn': checkIn,
      'checkOut': checkOut,
      'nights': nights,
      'totalAmount': totalAmount,
      'total': total,
      'status': status,
      'createdAt': createdAt,
    };
  }

  // Map -> Booking (to read from Firestore)
  factory Booking.fromMap(String id, Map<String, dynamic> data) {
    return Booking(
      id: id,
      bookingNumber: data['bookingNumber'] ?? 'Booking #LM-0000',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Guest',
      roomId: data['roomId'] ?? '',
      roomName: data['roomName'] ?? '',
      roomImage: data['roomImage'] ?? img1,
      mood: data['mood'] ?? 'Dark',
      brightness: (data['brightness'] ?? 7) as int,
      checkIn: data['checkIn'] ?? '',
      checkOut: data['checkOut'] ?? '',
      nights: (data['nights'] ?? 1) as int,
      totalAmount: (data['totalAmount'] ?? 0) as int,
      total: data['total'] ?? 'Rs. 0',
      status: data['status'] ?? 'Confirmed',
      createdAt: data['createdAt'] ?? '',
    );
  }
}

// ---------- Room Review data ----------
class RoomReview {
  final String id; // Firestore document id
  final String roomName;
  final String userId;
  final String userName;
  final int rating; // 1 to 5
  final String comment;
  final String createdAt;

  RoomReview({
    this.id = '',
    required this.roomName,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt = '',
  });

  // RoomReview -> Map (to save in Firestore)
  Map<String, dynamic> toMap() {
    return {
      'roomName': roomName,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }

  // Map -> RoomReview (to read from Firestore)
  factory RoomReview.fromMap(String id, Map<String, dynamic> data) {
    return RoomReview(
      id: id,
      roomName: data['roomName'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Guest',
      rating: (data['rating'] ?? 5) as int,
      comment: data['comment'] ?? '',
      createdAt: data['createdAt'] ?? '',
    );
  }
}

// ---------- Price helpers ----------
int parsePrice(String priceText) {
  String digits = priceText.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  return int.tryParse(digits) ?? 0;
}

String formatPrice(int amount) {
  String s = amount.toString();
  String result = '';
  int count = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) {
      result = ',$result';
    }
    result = s[i] + result;
    count++;
  }
  return 'Rs. $result';
}

// ---------- Photo header used by Login and Signup ----------
class PhotoHeader extends StatelessWidget {
  final String image;
  final double height;
  final String title;
  final String subtitle;
  final Function? onBack;

  const PhotoHeader({
    super.key,
    required this.image,
    required this.height,
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.chevron_left,
                    size: 44,
                    bgColor: Colors.black.withAlpha(110),
                    onTap: () {
                      if (onBack != null) {
                        onBack!();
                      }
                    },
                  ),
                ],
              ),
            ),

            // Title with a dark layer behind it
            Container(
              width: double.infinity,
              color: Colors.black.withAlpha(90),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: kMainText,
                          fontSize: 34,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(color: kOverPhoto, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Text field with an icon (pill shape) ----------
class LumoraTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final ValueChanged<String>? onChanged;

  const LumoraTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.onChanged,
  });

  @override
  State<LumoraTextField> createState() => _LumoraTextFieldState();
}

class _LumoraTextFieldState extends State<LumoraTextField> {
  bool hideText = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword ? hideText : false,
      onChanged: widget.onChanged,
      style: const TextStyle(color: kMainText, fontSize: 15),
      decoration: InputDecoration(
        filled: true,
        fillColor: kCard,
        hintText: widget.hint,
        hintStyle: const TextStyle(color: kMuted, fontSize: 15),
        prefixIcon: Icon(widget.icon, color: kMuted, size: 20),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  hideText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: kMuted,
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    hideText = !hideText;
                  });
                },
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// ---------- Pill button (lavender by default) ----------
class PillButton extends StatelessWidget {
  final String text;
  final double width;
  final double height;
  final double fontSize;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;
  final Function onTap;

  const PillButton({
    super.key,
    required this.text,
    required this.onTap,
    this.width = double.infinity,
    this.height = 56,
    this.fontSize = 16,
    this.bgColor = kLavender,
    this.textColor = kDarkText,
    this.borderColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: () {
          onTap();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: 0,
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
              color: textColor, fontSize: fontSize, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ---------- Round icon button ----------
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final double? radius;
  final double iconSize;
  final Color bgColor;
  final Color iconColor;
  final Function onTap;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.size,
    required this.onTap,
    this.radius,
    this.iconSize = 20,
    this.bgColor = kCard,
    this.iconColor = kMainText,
  });

  @override
  Widget build(BuildContext context) {
    double r = size / 2;
    if (radius != null) {
      r = radius!;
    }
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: () {
          onTap();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: iconColor,
          elevation: 0,
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)),
        ),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }
}

// ---------- Row of filter chips ----------
class ChipRow extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final Function onPick;

  const ChipRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> chips = [];
    for (int i = 0; i < labels.length; i++) {
      bool isSelected = (i == selected);
      chips.add(
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: () {
              onPick(i);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected ? kLavender : kCard,
              foregroundColor: isSelected ? kDarkText : kMainText,
              elevation: 0,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(19),
              ),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                color: isSelected ? kDarkText : kMainText,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
      );
      if (i < labels.length - 1) {
        chips.add(const SizedBox(width: 10));
      }
    }
    return Row(children: chips);
  }
}

// ---------- Section title with text on the right ----------
class SectionTitle extends StatelessWidget {
  final String title;
  final String rightText;

  const SectionTitle({super.key, required this.title, required this.rightText});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                color: kMainText, fontSize: 17, fontWeight: FontWeight.bold)),
        Text(rightText, style: const TextStyle(color: kMuted, fontSize: 13)),
      ],
    );
  }
}

// ---------- Small tag ----------
class Tag extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  const Tag({
    super.key,
    required this.text,
    required this.bgColor,
    required this.textColor,
    this.borderColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: textColor, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ---------- Photo card with text at the bottom ----------
class PhotoCard extends StatelessWidget {
  final String image;
  final double width;
  final double height;
  final double radius;
  final String title;
  final String subtitle;
  final double titleSize;
  final double subtitleSize;
  final bool selected;

  const PhotoCard({
    super.key,
    required this.image,
    required this.width,
    required this.height,
    required this.radius,
    required this.title,
    required this.subtitle,
    required this.titleSize,
    required this.subtitleSize,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: selected ? Border.all(color: kLavender, width: 3) : null,
        image: DecorationImage(image: roomImage(image), fit: BoxFit.cover),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(90),
              borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(selected ? radius - 3 : radius)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: kMainText,
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: TextStyle(color: kOverPhoto, fontSize: subtitleSize)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Mood card on the Room Detail screen ----------
class MoodCard extends StatelessWidget {
  final String image;
  final String name;
  final String text;
  final bool selected;
  final Function onPick;

  const MoodCard({
    super.key,
    required this.image,
    required this.name,
    required this.text,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        onPick();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        elevation: 0,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: PhotoCard(
        image: image,
        width: 100,
        height: 130,
        radius: 20,
        title: name,
        subtitle: text,
        titleSize: 13,
        subtitleSize: 10.5,
        selected: selected,
      ),
    );
  }
}

// ---------- Room type tile ----------
class RoomTypeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool hasBorder;

  const RoomTypeTile({
    super.key,
    required this.icon,
    required this.label,
    this.hasBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 75,
      height: 68,
      decoration: BoxDecoration(
        color: hasBorder ? Colors.transparent : kCard,
        borderRadius: BorderRadius.circular(18),
        border: hasBorder ? Border.all(color: kMuted.withAlpha(120)) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: kMainText, size: 22),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: kMuted, fontSize: 11.5)),
        ],
      ),
    );
  }
}

// ---------- Quick tool card ----------
class QuickToolCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;

  const QuickToolCard({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(100),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 95,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: kMainText,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                      Text(subtitle,
                          style: const TextStyle(
                              color: kOverPhoto, fontSize: 10.5)),
                    ],
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: kLavender,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.arrow_forward,
                      color: kDarkText, size: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Big room card on Home ----------
class BigRoomCard extends StatelessWidget {
  final Room room;
  final Function onTap;
  final bool isWishlisted;
  final Function? onToggleWishlist;

  const BigRoomCard({
    super.key,
    required this.room,
    required this.onTap,
    this.isWishlisted = false,
    this.onToggleWishlist,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Container(
            height: 190,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              image: DecorationImage(
                  image: roomImage(room.image), fit: BoxFit.cover),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tag(
                  text: '${room.mood} mood',
                  bgColor: Colors.black.withAlpha(130),
                  textColor: kMainText,
                ),
                RoundIconButton(
                  icon: isWishlisted ? Icons.favorite : Icons.favorite_border,
                  iconColor: isWishlisted ? kLavender : kMainText,
                  size: 38,
                  bgColor: Colors.black.withAlpha(130),
                  onTap: () {
                    if (onToggleWishlist != null) {
                      onToggleWishlist!();
                    }
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(room.name,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 19,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(room.details,
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(room.price,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        const Text('/night',
                            style: TextStyle(color: kMuted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                PillButton(
                  text: 'View Room',
                  height: 46,
                  fontSize: 15,
                  onTap: () {
                    onTap();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Wishlist card ----------
class WishlistCard extends StatelessWidget {
  final Room room;
  final Function onRemove;
  final Function? onBook;

  const WishlistCard({
    super.key,
    required this.room,
    required this.onRemove,
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 138,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: DecorationImage(
                  image: roomImage(room.image), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 180,
            height: 138,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(room.name,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text(room.details,
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                      ],
                    ),
                    RoundIconButton(
                      icon: Icons.favorite,
                      size: 30,
                      bgColor: Colors.transparent,
                      onTap: () {
                        onRemove();
                      },
                    ),
                  ],
                ),
                Tag(
                  text: '${room.mood} mood',
                  bgColor: kSoftBrown,
                  textColor: kMainText,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(room.price,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        const Text('/night',
                            style: TextStyle(color: kMuted, fontSize: 10)),
                      ],
                    ),
                    PillButton(
                      text: 'Book',
                      width: 60,
                      height: 38,
                      fontSize: 13,
                      onTap: () {
                        if (onBook != null) {
                          onBook!();
                        }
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

// ---------- Booking card on the Orders screen ----------
class BookingCard extends StatelessWidget {
  final String image;
  final String status;
  final String title;
  final String bookingNumber;
  final String mood;
  final String checkIn;
  final String checkOut;
  final String total;
  final String nights;
  final String actionLabel;
  final Function? onCancel;

  const BookingCard({
    super.key,
    required this.image,
    required this.status,
    required this.title,
    required this.bookingNumber,
    required this.mood,
    required this.checkIn,
    required this.checkOut,
    required this.total,
    required this.nights,
    this.actionLabel = 'Cancel',
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    Color tagBg = Colors.black.withAlpha(140);
    Color tagText = kMainText;
    if (status == 'Confirmed') {
      tagBg = kLavender;
      tagText = kDarkText;
    }

    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Column(
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              image: DecorationImage(
                  image: roomImage(image), fit: BoxFit.cover),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  child: Row(
                    children: [
                      Tag(text: status, bgColor: tagBg, textColor: tagText),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  color: Colors.black.withAlpha(100),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  color: kMainText,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold)),
                          Text(bookingNumber,
                              style: const TextStyle(
                                  color: kOverPhoto, fontSize: 12)),
                        ],
                      ),
                      Text(mood,
                          style: const TextStyle(
                              color: kMainText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Check-in',
                            style: TextStyle(color: kMuted, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(checkIn,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                        width: 1,
                        height: 36,
                        color: Colors.white.withAlpha(30)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Check-out',
                            style: TextStyle(color: kMuted, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(checkOut,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(total,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 19,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        Text('· $nights',
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                      ],
                    ),
                    PillButton(
                      text: actionLabel,
                      width: 86,
                      height: 44,
                      fontSize: 13,
                      bgColor: Colors.transparent,
                      textColor: kMainText,
                      borderColor: Colors.white.withAlpha(60),
                      onTap: () {
                        if (onCancel != null) {
                          onCancel!();
                        }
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

// ---------- Stat tile on the Admin dashboard ----------
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    Color labelColor = highlight ? kDarkText : kMuted;
    Color valueColor = highlight ? kDarkText : kMainText;

    return Container(
      width: 154,
      height: 94,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? kLavender : kCard,
        borderRadius: BorderRadius.circular(22),
        border: highlight
            ? null
            : Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(color: labelColor, fontSize: 13)),
              Icon(icon, color: labelColor, size: 18),
            ],
          ),
          Text(value,
              style: TextStyle(
                  color: valueColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ---------- Recent booking row on the Admin dashboard ----------
class RecentBookingRow extends StatelessWidget {
  final String image;
  final String name;
  final String info;
  final String price;

  const RecentBookingRow({
    super.key,
    required this.image,
    required this.name,
    required this.info,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  image: DecorationImage(
                      image: roomImage(image), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: kMainText,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(info,
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(price,
                style: const TextStyle(
                    color: kMainText,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ---------- Room row on the Admin rooms screen ----------
class AdminRoomRow extends StatelessWidget {
  final Room room;
  final Function onEdit;
  final Function onDelete;

  const AdminRoomRow({
    super.key,
    required this.room,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Tag statusTag = Tag(
      text: room.status,
      bgColor: Colors.transparent,
      textColor: kMainText,
      borderColor: Colors.white.withAlpha(70),
    );
    if (room.status == 'Available') {
      statusTag = Tag(
        text: room.status,
        bgColor: kLavender,
        textColor: kDarkText,
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                  image: roomImage(room.image), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 215,
            height: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(room.name,
                            style: const TextStyle(
                                color: kMainText,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('Room ${room.number} · ${room.mood} mood',
                            style:
                                const TextStyle(color: kMuted, fontSize: 12)),
                      ],
                    ),
                    statusTag,
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(room.price,
                        style: const TextStyle(
                            color: kMainText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.edit_outlined,
                          size: 38,
                          iconSize: 18,
                          bgColor: kSoftBrown,
                          onTap: () {
                            onEdit();
                          },
                        ),
                        const SizedBox(width: 8),
                        RoundIconButton(
                          icon: Icons.delete_outline,
                          size: 38,
                          iconSize: 18,
                          bgColor: kSoftBrown,
                          onTap: () {
                            onDelete();
                          },
                        ),
                      ],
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

// ---------- One number in the Users summary banner ----------
class SummaryStat extends StatelessWidget {
  final String number;
  final String label;

  const SummaryStat({super.key, required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(number,
            style: const TextStyle(
                color: kMainText, fontSize: 28, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: kMainText, fontSize: 12)),
      ],
    );
  }
}

// ---------- User row on the Admin users screen ----------
class UserRow extends StatelessWidget {
  final String initials;
  final String name;
  final String email;
  final String role;
  final Color avatarColor;
  final Color avatarTextColor;
  final Function? onMenuTap;

  const UserRow({
    super.key,
    required this.initials,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarColor,
    required this.avatarTextColor,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    Color tagBg = kSoftBrown;
    Color tagText = kMainText;
    if (role == 'Admin') {
      tagBg = kLavender;
      tagText = kDarkText;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: avatarColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(initials,
                    style: TextStyle(
                        color: avatarTextColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: kMainText,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(email,
                      style: const TextStyle(color: kMuted, fontSize: 11.5)),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Tag(text: role, bgColor: tagBg, textColor: tagText),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  if (onMenuTap != null) {
                    onMenuTap!();
                  }
                },
                child: const Icon(Icons.more_vert, color: kMainText, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------- Bottom bar ----------
// ---------- Bottom bar ----------
class BottomBar extends StatelessWidget {
  final List<IconData> icons;
  final List<String> labels;
  final int activeIndex;
  final List<dynamic> screens; // Changed from List<Widget> to List<dynamic>

  const BottomBar({
    super.key,
    required this.icons,
    required this.labels,
    required this.activeIndex,
    required this.screens,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> items = [];
    for (int i = 0; i < icons.length; i++) {
      if (i == activeIndex) {
        items.add(
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: kLavender,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icons[i], color: kDarkText, size: 22),
                const SizedBox(width: 8),
                Text(labels[i],
                    style: const TextStyle(
                        color: kDarkText,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      } else {
        items.add(
          GestureDetector(
            onTap: () {
              if (screens[i] == 'LOGOUT') {
                FirebaseService.logOut();
                Navigator.popUntil(context, (route) => route.isFirst);
              } else if (screens[i] == 'PROFILE') {
                showProfileSheet(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => screens[i] as Widget,
                  ),
                );
              }
            },
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              child: Icon(icons[i], color: kMainText, size: 22),
            ),
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: Colors.white.withAlpha(15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: items,
        ),
      ),
    );
  }
}

// Guest bar
class GuestBar extends StatelessWidget {
  final int activeIndex;

  const GuestBar({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return BottomBar(
      icons: const [
        Icons.home_outlined,
        Icons.description_outlined,
        Icons.favorite_border,
        Icons.person_outline,
      ],
      labels: const ['Home', 'Orders', 'Wishlist', 'Profile'],
      activeIndex: activeIndex,
      screens: [
        const HomeScreen(),
        const OrdersScreen(),
        const WishlistScreen(),
        'PROFILE',
      ],
    );
  }
}

// ---------- Profile & Logout popup for Guest bottom bar ----------
void showProfileSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return FutureBuilder<AppUser?>(
        future: FirebaseService.getCurrentUser(),
        builder: (context, snapshot) {
          AppUser? user = snapshot.data;
          String displayName = user?.name ?? 'Guest';
          String displayEmail = user?.email ?? 'Not logged in';
          String displayPhone = user?.phone ?? '';
          String displayRole = (user?.role ?? 'user') == 'admin' ? 'Admin' : 'Guest';
          String initials = user?.initials ?? 'G';

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kLavender,
                        borderRadius: BorderRadius.circular(27),
                      ),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: kDarkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: kMainText,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayEmail,
                            style: const TextStyle(color: kMuted, fontSize: 13),
                          ),
                          if (displayPhone.isNotEmpty)
                            Text(
                              displayPhone,
                              style: const TextStyle(color: kMuted, fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                    Tag(
                      text: displayRole,
                      bgColor: kSoftBrown,
                      textColor: kMainText,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                PillButton(
                  text: user == null ? 'Log In' : 'Log Out',
                  height: 52,
                  fontSize: 16,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    if (user != null) {
                      await FirebaseService.logOut();
                    }
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

// Admin bar
class AdminBar extends StatelessWidget {
  final int activeIndex;

  const AdminBar({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return BottomBar(
      icons: const [
        Icons.grid_view_outlined,
        Icons.bed_outlined,
        Icons.people_outline,
        Icons.logout,
      ],
      labels: const ['Dashboard', 'Rooms', 'Users', 'Logout'],
      activeIndex: activeIndex,
      screens: [
        const AdminDashboardScreen(),
        const AdminRoomsScreen(),
        const AdminUsersScreen(),
        'LOGOUT',
      ],
    );
  }
}


// ---------- Makes any widget tappable ----------
// workaround: ElevatedButton is the tap area (no GestureDetector)
class TapArea extends StatelessWidget {
  final Widget child;
  final double radius;
  final Function onTap;

  const TapArea({
    super.key,
    required this.child,
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        onTap();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        elevation: 0,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      child: child,
    );
  }
}

// ---------- Picks the right image for a room ----------
// link (http) -> internet image, "lib/..." -> asset image, otherwise -> photo from gallery
ImageProvider roomImage(String path) {
  if (path.isEmpty) {
    return const AssetImage(img1);
  }
  if (path.startsWith('http')) {
    return NetworkImage(path);
  }
  if (path.startsWith('lib/')) {
    return AssetImage(path);
  }
  try {
    return MemoryImage(base64Decode(path)); // gallery photo saved as text
  } catch (e) {
    return const AssetImage(img1);
  }
}