import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'widgets.dart';

// =====================================================================
// All Firebase work (Auth, Rooms, Users, Bookings, Wishlist, Reviews, Seed)
// is kept in this one simple class with clear function names.
// =====================================================================
class FirebaseService {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  // ===================================================================
  // 1) AUTHENTICATION
  // ===================================================================

  // Current logged-in user id (empty string if logged out)
  static String getCurrentUserId() {
    return auth.currentUser?.uid ?? '';
  }

  // AUTH: Sign up
  // 1) create the account  2) save name, email, phone and role in Firestore
  static Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    UserCredential result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await db.collection('users').doc(result.user!.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'role': 'user', // every new account is a normal user
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // AUTH: Log in
  // returns the role ("admin" or "user") of the person
  static Future<String> logIn(String email, String password) async {
    UserCredential result = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    DocumentSnapshot doc =
        await db.collection('users').doc(result.user!.uid).get();
    if (doc.exists) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      String role = (data['role'] ?? 'user').toString().toLowerCase();
      return role;
    }
    return 'user';
  }

  // AUTH: Log out
  static Future<void> logOut() async {
    await auth.signOut();
  }

  // AUTH: Forgot password (sends a reset link to the email)
  static Future<void> resetPassword(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  // ===================================================================
  // 2) USERS CRUD  (collection: users)
  // ===================================================================

  // READ: get the currently logged-in user profile
  static Future<AppUser?> getCurrentUser() async {
    User? current = auth.currentUser;
    if (current == null) return null;

    DocumentSnapshot doc = await db.collection('users').doc(current.uid).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }

    // Fallback if auth user exists without a Firestore doc
    String fallbackName = (current.email ?? 'Guest').split('@')[0];
    return AppUser(
      id: current.uid,
      name: fallbackName,
      email: current.email ?? '',
      role: 'user',
    );
  }

  // CREATE: add a user record in Firestore (used by Admin panel)
  static Future<void> addUser(AppUser user) async {
    await db.collection('users').add(user.toMap());
  }

  // READ: get all users
  static Future<List<AppUser>> getUsers() async {
    QuerySnapshot snapshot = await db.collection('users').get();
    List<AppUser> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // READ: get one user by id
  static Future<AppUser?> getUserById(String id) async {
    DocumentSnapshot doc = await db.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // UPDATE: update a user's details or role
  static Future<void> updateUser(AppUser user) async {
    await db.collection('users').doc(user.id).update(user.toMap());
  }

  // UPDATE: change only a user's role ("admin" or "user")
  static Future<void> updateUserRole(String id, String role) async {
    await db.collection('users').doc(id).update({'role': role});
  }

  // DELETE: delete a user record from Firestore
  static Future<void> deleteUser(String id) async {
    await db.collection('users').doc(id).delete();
  }

  // ===================================================================
  // 3) ROOMS CRUD  (collection: rooms)
  // ===================================================================

  // CREATE: add a new room
  static Future<void> addRoom(Room room) async {
    await db.collection('rooms').add(room.toMap());
  }

  // READ: get all rooms
  static Future<List<Room>> getRooms() async {
    QuerySnapshot snapshot = await db.collection('rooms').get();
    List<Room> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Room.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // READ: get rooms by category (e.g. "Deluxe", "Suite", "Family", "Penthouse")
  static Future<List<Room>> getRoomsByCategory(String category) async {
    QuerySnapshot snapshot = await db
        .collection('rooms')
        .where('category', isEqualTo: category)
        .get();
    List<Room> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Room.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // READ: get rooms by mood (e.g. "Dark", "Natural", "Bright")
  static Future<List<Room>> getRoomsByMood(String mood) async {
    QuerySnapshot snapshot = await db
        .collection('rooms')
        .where('mood', isEqualTo: mood)
        .get();
    List<Room> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Room.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // READ: get one room by Firestore document id
  static Future<Room?> getRoomById(String id) async {
    if (id.isEmpty) return null;
    DocumentSnapshot doc = await db.collection('rooms').doc(id).get();
    if (!doc.exists) return null;
    return Room.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // READ: find one room by its name
  static Future<Room?> getRoomByName(String name) async {
    QuerySnapshot snapshot = await db
        .collection('rooms')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    var doc = snapshot.docs.first;
    return Room.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // UPDATE: update a room
  static Future<void> updateRoom(Room room) async {
    await db.collection('rooms').doc(room.id).update(room.toMap());
  }

  // UPDATE: change only a room's status ("Available" or "Booked")
  static Future<void> updateRoomStatus(String id, String status) async {
    if (id.isEmpty) return;
    await db.collection('rooms').doc(id).update({'status': status});
  }

  // DELETE: delete a room
  static Future<void> deleteRoom(String id) async {
    await db.collection('rooms').doc(id).delete();
  }

  // ===================================================================
  // 4) WISHLIST CRUD  (subcollection: users/{uid}/wishlist)
  // ===================================================================

  // Helper key for a wishlist document
  static String _wishlistKey(Room room) {
    if (room.id.isNotEmpty) return room.id;
    return room.name.toLowerCase().replaceAll(' ', '_');
  }

  // CREATE: add a room to the logged-in user's wishlist
  static Future<void> addToWishlist(Room room) async {
    String uid = getCurrentUserId();
    if (uid.isEmpty) return;
    await db
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .doc(_wishlistKey(room))
        .set(room.toMap());
  }

  // READ: get all rooms saved in the logged-in user's wishlist
  static Future<List<Room>> getWishlist() async {
    String uid = getCurrentUserId();
    if (uid.isEmpty) return [];
    QuerySnapshot snapshot =
        await db.collection('users').doc(uid).collection('wishlist').get();
    List<Room> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Room.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // READ: get the ids/names of wishlisted rooms (for heart icons)
  static Future<Set<String>> getWishlistIds() async {
    List<Room> items = await getWishlist();
    Set<String> ids = {};
    for (int i = 0; i < items.length; i++) {
      ids.add(items[i].id);
      ids.add(items[i].name);
    }
    return ids;
  }

  // READ: check if one room is in the user's wishlist
  static Future<bool> isRoomInWishlist(String roomIdOrName) async {
    Set<String> ids = await getWishlistIds();
    return ids.contains(roomIdOrName);
  }

  // DELETE: remove a room from the logged-in user's wishlist
  static Future<void> removeFromWishlist(String roomId) async {
    String uid = getCurrentUserId();
    if (uid.isEmpty) return;
    await db
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .doc(roomId)
        .delete();
  }

  // TOGGLE: add if missing, remove if already saved. Returns true if now saved.
  static Future<bool> toggleWishlist(Room room) async {
    String uid = getCurrentUserId();
    if (uid.isEmpty) return false;
    String key = _wishlistKey(room);
    DocumentReference ref =
        db.collection('users').doc(uid).collection('wishlist').doc(key);
    DocumentSnapshot doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
      return false;
    } else {
      await ref.set(room.toMap());
      return true;
    }
  }

  // ===================================================================
  // 5) BOOKINGS / ORDERS CRUD  (collection: bookings)
  // ===================================================================

  // CREATE: save a new booking
  static Future<void> addBooking(Booking booking) async {
    await db.collection('bookings').add(booking.toMap());
  }

  // READ: get bookings for the currently logged-in user
  static Future<List<Booking>> getUserBookings() async {
    String uid = getCurrentUserId();
    if (uid.isEmpty) return [];
    QuerySnapshot snapshot = await db
        .collection('bookings')
        .where('userId', isEqualTo: uid)
        .get();
    List<Booking> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Booking.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    // Sort newest first
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // READ: get all bookings (for Admin Dashboard)
  static Future<List<Booking>> getAllBookings() async {
    QuerySnapshot snapshot = await db.collection('bookings').get();
    List<Booking> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Booking.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    // Sort newest first
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // UPDATE: update a full booking
  static Future<void> updateBooking(Booking booking) async {
    await db.collection('bookings').doc(booking.id).update(booking.toMap());
  }

  // UPDATE: change only a booking's status (Confirmed / Pending / Completed / Cancelled)
  static Future<void> updateBookingStatus(String id, String status) async {
    await db.collection('bookings').doc(id).update({'status': status});
  }

  // DELETE: delete a booking
  static Future<void> deleteBooking(String id) async {
    await db.collection('bookings').doc(id).delete();
  }

  // ===================================================================
  // 6) REVIEWS CRUD  (collection: reviews)
  // ===================================================================

  // CREATE: add a review for a room
  static Future<void> addReview(RoomReview review) async {
    await db.collection('reviews').add(review.toMap());
  }

  // READ: get all reviews for a specific room
  static Future<List<RoomReview>> getRoomReviews(String roomName) async {
    QuerySnapshot snapshot = await db
        .collection('reviews')
        .where('roomName', isEqualTo: roomName)
        .get();
    List<RoomReview> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(RoomReview.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // UPDATE: edit a review
  static Future<void> updateReview(RoomReview review) async {
    await db.collection('reviews').doc(review.id).update(review.toMap());
  }

  // DELETE: remove a review
  static Future<void> deleteReview(String id) async {
    await db.collection('reviews').doc(id).delete();
  }

  // ===================================================================
  // 7) SEED DATA (runs once if Firestore "rooms" collection is empty)
  // ===================================================================
  static Future<void> seedSampleData() async {
    // 1) Seed rooms only if empty
    QuerySnapshot roomSnap = await db.collection('rooms').limit(1).get();
    if (roomSnap.docs.isEmpty) {
      List<Room> sampleRooms = [
        Room(
          name: 'Royal Suite',
          number: '701',
          details: 'King bed · 2 guests · 52 m²',
          price: 'Rs. 28,000',
          mood: 'Dark',
          category: 'Suite',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=1080&q=80',
        ),
        Room(
          name: 'Urban Deluxe',
          number: '405',
          details: 'Queen bed · 2 guests · 35 m²',
          price: 'Rs. 16,500',
          mood: 'Natural',
          category: 'Deluxe',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=1080&q=80',
        ),
        Room(
          name: 'Garden Room',
          number: '204',
          details: 'Double bed · 3 guests · 38 m²',
          price: 'Rs. 14,000',
          mood: 'Bright',
          category: 'Deluxe',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=1080&q=80',
        ),
        Room(
          name: 'Velvet Executive Suite',
          number: '802',
          details: 'King bed · 2 guests · 60 m²',
          price: 'Rs. 32,000',
          mood: 'Dark',
          category: 'Suite',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=1080&q=80',
        ),
        Room(
          name: 'Family Suite',
          number: '510',
          details: '2 Queen beds · 4 guests · 65 m²',
          price: 'Rs. 24,500',
          mood: 'Natural',
          category: 'Family',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=1080&q=80',
        ),
        Room(
          name: 'Skyline Penthouse',
          number: '901',
          details: 'King bed · 3 guests · 95 m²',
          price: 'Rs. 45,000',
          mood: 'Bright',
          category: 'Penthouse',
          status: 'Booked',
          image:
              'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=1080&q=80',
        ),
        Room(
          name: 'Cedar Deluxe Room',
          number: '312',
          details: 'Queen bed · 2 guests · 34 m²',
          price: 'Rs. 18,000',
          mood: 'Natural',
          category: 'Deluxe',
          status: 'Available',
          image:
              'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=1080&q=80',
        ),
        Room(
          name: 'Cloud Studio Deluxe',
          number: '608',
          details: 'King bed · 2 guests · 42 m²',
          price: 'Rs. 21,000',
          mood: 'Bright',
          category: 'Deluxe',
          status: 'Booked',
          image:
              'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=1080&q=80',
        ),
      ];

      for (int i = 0; i < sampleRooms.length; i++) {
        await addRoom(sampleRooms[i]);
      }
    }

    // 2) Seed sample reviews only if empty
    QuerySnapshot reviewSnap = await db.collection('reviews').limit(1).get();
    if (reviewSnap.docs.isEmpty) {
      List<RoomReview> sampleReviews = [
        RoomReview(
          roomName: 'Royal Suite',
          userId: 'seed_1',
          userName: 'Sara Ahmed',
          rating: 5,
          comment: 'Dim ambient lighting made the suite feel so calm and luxurious.',
          createdAt: DateTime.now().toIso8601String(),
        ),
        RoomReview(
          roomName: 'Urban Deluxe',
          userId: 'seed_2',
          userName: 'Zainab Hussain',
          rating: 5,
          comment: 'Warm natural light and super comfortable bed. Would stay again!',
          createdAt: DateTime.now().toIso8601String(),
        ),
        RoomReview(
          roomName: 'Garden Room',
          userId: 'seed_3',
          userName: 'Ali Raza',
          rating: 4,
          comment: 'Bright, airy and spotless. Loved the peaceful morning vibe.',
          createdAt: DateTime.now().toIso8601String(),
        ),
      ];

      for (int i = 0; i < sampleReviews.length; i++) {
        await addReview(sampleReviews[i]);
      }
    }
  }
}