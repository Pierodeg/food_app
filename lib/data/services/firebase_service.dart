import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Utente corrente
  User? get currentUser => _auth.currentUser;
  String? get userId => _auth.currentUser?.uid;

  // Riferimento alla collezione dell'utente
  CollectionReference userCollection(String collection) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection(collection);
  }

  // Stream utente autenticato
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}