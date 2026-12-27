// Colors, image paths and sizes used by all screens

// ---------- Colors (design system) ----------
import 'dart:ui';

const Color kBg = Color(0xFF14110F); // page background
const Color kCard = Color(0xFF241D18); // cards and inputs
const Color kLavender = Color(0xFFE6E0F0); // main accent
const Color kDarkText = Color(0xFF17120F); // text on lavender
const Color kMainText = Color(0xFFF3EFF8); // main text
const Color kMuted = Color(0xFFB8ABA0); // muted text
const Color kOverPhoto = Color(0xFFD3C8E2); // secondary text over photos
const Color kMocha = Color(0xFF6F4E37); // mocha accent
const Color kSoftBrown = Color(0xFF3A2F27); // small buttons and tags

// ---------- Image paths (my files are in lib/Assets) ----------
const String img1 = 'lib/Assets/img1.png'; // Dark mood
const String img2 = 'lib/Assets/img2.png'; // Natural mood
const String img3 = 'lib/Assets/img3.png'; // Bright mood

// ---------- Height of the scrolling area on screens with a bottom bar ----------
// workaround: no Expanded, so the ListView gets a fixed height.
// If you see a yellow overflow stripe, make this number smaller.
const double listHeight = 640;
