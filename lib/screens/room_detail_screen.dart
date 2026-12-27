import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 5: ROOM DETAIL
// =====================================================================
class RoomDetailScreen extends StatefulWidget {
  final String roomName;

  const RoomDetailScreen({super.key, this.roomName = 'Royal Suite'});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  int selectedMood = 0; // 0 Dark, 1 Natural, 2 Bright
  int selectedTab = 0; // 0 Lighting, 1 Amenities, 2 Reviews, 3 Rules
  int level = 7; // brightness level from 1 to 10
  bool lightOn = true; // power button

  // Mood data
  final List<String> moodImages = [img1, img2, img3];
  final List<String> moodNames = ['Dark', 'Natural', 'Bright'];
  final List<String> moodTexts = ['Cozy & calm', 'Balanced', 'Fresh & airy'];

  // Build the small bars of the brightness control
  // workaround: no Slider, so a row of small Containers is used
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
        // this one is the round "thumb"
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
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- Big photo header -----
          Container(
            height: 430,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(moodImages[selectedMood]),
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
                              icon: Icons.favorite_border,
                              size: 44,
                              bgColor: Colors.black.withAlpha(110),
                              onTap: () {},
                            ),
                            const SizedBox(width: 10),
                            RoundIconButton(
                              icon: Icons.more_horiz,
                              size: 44,
                              bgColor: Colors.black.withAlpha(110),
                              onTap: () {},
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
                        Text(widget.roomName,
                            style: const TextStyle(
                                color: kMainText, fontSize: 30, fontWeight: FontWeight.bold)),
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

                // ----- 3 mood cards (selected one has a lavender border) -----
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
                const SizedBox(height: 14),

                // ----- Your Stay card -----
                Container(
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
                          Icon(Icons.edit_outlined, color: kMainText, size: 18),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Check-in',
                                  style:
                                      TextStyle(color: kMuted, fontSize: 12)),
                              SizedBox(height: 2),
                              Text('12 Nov · 2:00 PM',
                                  style: TextStyle(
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
                            children: const [
                              Text('Check-out',
                                  style:
                                      TextStyle(color: kMuted, fontSize: 12)),
                              SizedBox(height: 2),
                              Text('15 Nov · 11:00 AM',
                                  style: TextStyle(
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
                const SizedBox(height: 20),

                // ----- Total and Book Now -----
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Total · 3 nights',
                            style: TextStyle(color: kMuted, fontSize: 12)),
                        SizedBox(height: 2),
                        Text('Rs. 84,000',
                            style: TextStyle(
                                color: kMainText,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    PillButton(
                      text: 'Book Now',
                      width: 150,
                      height: 54,
                      fontSize: 16,
                      onTap: () {
                        // later: go to Orders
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
