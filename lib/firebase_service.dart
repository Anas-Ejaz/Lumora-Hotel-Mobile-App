import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'widgets.dart';

// All Firebase work is kept in this one class
class FirebaseService {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  // ---------- AUTH: Sign up ----------
  // 1) create the account  2) save name, phone and role in Firestore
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
    });
  }

  // ---------- AUTH: Log in ----------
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
      String role = data['role'] ?? 'user';
      return role;
    }
    return 'user';
  }

  // ---------- AUTH: Log out ----------
  static Future<void> logOut() async {
    await auth.signOut();
  }

  // ---------- CRUD: Create a room ----------
  static Future<void> addRoom(Room room) async {
    await db.collection('rooms').add(room.toMap());
  }

  // ---------- CRUD: Read all rooms ----------
  static Future<List<Room>> getRooms() async {
    QuerySnapshot snapshot = await db.collection('rooms').get();
    List<Room> list = [];
    for (int i = 0; i < snapshot.docs.length; i++) {
      var doc = snapshot.docs[i];
      list.add(Room.fromMap(doc.id, doc.data() as Map<String, dynamic>));
    }
    return list;
  }

  // ---------- CRUD: Update a room ----------
  static Future<void> updateRoom(Room room) async {
    await db.collection('rooms').doc(room.id).update(room.toMap());
  }

  // ---------- CRUD: Delete a room ----------
  static Future<void> deleteRoom(String id) async {
    await db.collection('rooms').doc(id).delete();
  }
}