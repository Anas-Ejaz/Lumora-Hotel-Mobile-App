import 'package:flutter/material.dart';

import '../constants.dart';
import '../firebase_service.dart';
import '../widgets.dart';

// =====================================================================
// SCREEN 10: ADMIN USERS  (CRUD with Firebase)
// =====================================================================
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController roleController = TextEditingController();

  int selectedChip = 0; // 0 All, 1 Guests, 2 Admins
  List<AppUser> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    roleController.dispose();
    super.dispose();
  }

  // ---------- READ: get all users from Firebase ----------
  Future<void> loadUsers() async {
    List<AppUser> list = await FirebaseService.getUsers();
    if (!mounted) return;
    setState(() {
      users = list;
      isLoading = false;
    });
  }

  // ---------- DELETE: remove a user from Firebase ----------
  Future<void> deleteUser(String id) async {
    await FirebaseService.deleteUser(id);
    loadUsers();
  }

  // Filter users by search text and role chip
  List<AppUser> getFilteredUsers() {
    String query = searchController.text.trim().toLowerCase();
    List<AppUser> result = [];
    for (int i = 0; i < users.length; i++) {
      AppUser u = users[i];
      bool isAdmin = u.role.toLowerCase() == 'admin';
      bool roleMatch = selectedChip == 0 ||
          (selectedChip == 1 && !isAdmin) ||
          (selectedChip == 2 && isAdmin);
      bool searchMatch = query.isEmpty ||
          u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
      if (roleMatch && searchMatch) {
        result.add(u);
      }
    }
    return result;
  }

  // Count admins & guests
  int getAdminCount() {
    int count = 0;
    for (int i = 0; i < users.length; i++) {
      if (users[i].role.toLowerCase() == 'admin') count++;
    }
    return count;
  }

  // ---------- CREATE and UPDATE: popup to add or edit a user ----------
  void showUserDialog(AppUser? user) {
    nameController.text = user?.name ?? '';
    emailController.text = user?.email ?? '';
    phoneController.text = user?.phone ?? '';
    roleController.text = user?.role ?? 'user';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: kBg,
          title: Text(
            user == null ? 'Add User' : 'Edit User',
            style: const TextStyle(
                color: kMainText, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LumoraTextField(
                  controller: nameController,
                  hint: 'Full name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 10),
                LumoraTextField(
                  controller: emailController,
                  hint: 'Email address',
                  icon: Icons.mail_outline,
                ),
                const SizedBox(height: 10),
                LumoraTextField(
                  controller: phoneController,
                  hint: 'Phone number',
                  icon: Icons.phone_outlined,
                ),
                const SizedBox(height: 10),
                LumoraTextField(
                  controller: roleController,
                  hint: 'Role (user or admin)',
                  icon: Icons.shield_outlined,
                ),
              ],
            ),
          ),
          actions: [
            PillButton(
              text: 'Cancel',
              width: 100,
              height: 44,
              fontSize: 14,
              bgColor: Colors.transparent,
              textColor: kMainText,
              borderColor: Colors.white.withAlpha(50),
              onTap: () => Navigator.pop(dialogContext),
            ),
            PillButton(
              text: 'Save',
              width: 100,
              height: 44,
              fontSize: 14,
              onTap: () async {
                String role = roleController.text.trim().toLowerCase();
                if (role != 'admin') role = 'user';

                AppUser newUser = AppUser(
                  id: user?.id ?? '',
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  phone: phoneController.text.trim(),
                  role: role,
                  createdAt: user?.createdAt ?? DateTime.now().toIso8601String(),
                );

                if (user == null) {
                  await FirebaseService.addUser(newUser);
                } else {
                  await FirebaseService.updateUser(newUser);
                }

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                loadUsers();
              },
            ),
          ],
        );
      },
    );
  }

  // Row menu for Edit / Toggle Role / Delete
  void showUserMenu(AppUser user) {
    bool isAdmin = user.role.toLowerCase() == 'admin';
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                    color: kMainText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                user.email,
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              PillButton(
                text: 'Edit Details',
                height: 44,
                fontSize: 14,
                bgColor: kSoftBrown,
                textColor: kMainText,
                onTap: () {
                  Navigator.pop(sheetContext);
                  showUserDialog(user);
                },
              ),
              const SizedBox(height: 10),
              PillButton(
                text: isAdmin ? 'Change Role to Guest' : 'Make Admin',
                height: 44,
                fontSize: 14,
                onTap: () async {
                  await FirebaseService.updateUserRole(
                      user.id, isAdmin ? 'user' : 'admin');
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  loadUsers();
                },
              ),
              const SizedBox(height: 10),
              PillButton(
                text: 'Delete User',
                height: 44,
                fontSize: 14,
                bgColor: Colors.transparent,
                textColor: Colors.redAccent,
                borderColor: Colors.redAccent.withAlpha(120),
                onTap: () async {
                  await deleteUser(user.id);
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<AppUser> filtered = getFilteredUsers();
    int adminCount = getAdminCount();
    int guestCount = users.length - adminCount;

    List<Widget> rows = [];
    for (int i = 0; i < filtered.length; i++) {
      AppUser u = filtered[i];
      bool isEven = i % 2 == 0;
      rows.add(
        UserRow(
          initials: u.initials,
          name: u.name.isEmpty ? 'Unnamed' : u.name,
          email: u.email,
          role: u.role.toLowerCase() == 'admin' ? 'Admin' : 'Guest',
          avatarColor: isEven ? kLavender : kMocha,
          avatarTextColor: isEven ? kDarkText : kMainText,
          onMenuTap: () => showUserMenu(u),
        ),
      );
      rows.add(const SizedBox(height: 10));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                children: [
                  // Title row with add-user button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Admin panel',
                              style: TextStyle(color: kMuted, fontSize: 12)),
                          Text('Manage Users',
                              style: TextStyle(
                                  color: kMainText,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.person_add_alt_1,
                        size: 52,
                        bgColor: kLavender,
                        iconColor: kDarkText,
                        iconSize: 24,
                        onTap: () => showUserDialog(null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Summary banner over a photo
                  Container(
                    height: 108,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      image: const DecorationImage(
                        image: AssetImage(img2),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(150),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SummaryStat(
                              number: '${users.length}', label: 'Total users'),
                          Container(
                              width: 1,
                              height: 46,
                              color: Colors.white.withAlpha(40)),
                          SummaryStat(
                              number: '$guestCount', label: 'Guests'),
                          Container(
                              width: 1,
                              height: 46,
                              color: Colors.white.withAlpha(40)),
                          SummaryStat(
                              number: '$adminCount', label: 'Admins'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search
                  LumoraTextField(
                    controller: searchController,
                    hint: 'Search by name or email',
                    icon: Icons.search,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),

                  // Filter chips
                  ChipRow(
                    labels: const ['All', 'Guests', 'Admins'],
                    selected: selectedChip,
                    onPick: (int index) {
                      setState(() {
                        selectedChip = index;
                      });
                    },
                  ),
                  const SizedBox(height: 14),

                  // User rows
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(color: kLavender),
                      ),
                    )
                  else if (rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No users found.',
                          style: TextStyle(color: kMuted, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    Column(children: rows),
                ],
              ),
            ),

            // Admin bottom bar (Users is active)
            const AdminBar(activeIndex: 2),
          ],
        ),
      ),
    );
  }
}
