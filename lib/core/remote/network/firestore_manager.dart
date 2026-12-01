import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movies/data/model/user_model.dart';
import 'package:movies/data/model/movie_model.dart';

class FirestoreManager {
  static UserModel? currentUser;

  static const String _webClientId =
      '189621243370-0so7ndn61p02ujgg1s7hk9rmm26rtsl2.apps.googleusercontent.com';

  static CollectionReference<UserModel> getUsersCollection() {
    return FirebaseFirestore.instance
        .collection(UserModel.collectionName)
        .withConverter<UserModel>(
      fromFirestore: (snapshot, options) =>
          UserModel.fromFireStore(snapshot.data()),
      toFirestore: (user, options) => user.toFireStore(),
    );
  }

  static Future<void> addUser(UserModel user) async {
    currentUser = user;
    await getUsersCollection().doc(user.id).set(user);
  }

  static Future<UserModel?> getUser() async {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final DocumentSnapshot<UserModel> doc =
    await getUsersCollection().doc(uid).get();
    currentUser = doc.data();
    return currentUser;
  }
  static CollectionReference<MovieModel>? getWatchlistCollection() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    return getUsersCollection()
        .doc(uid)
        .collection('watchlist')
        .withConverter<MovieModel>(
      fromFirestore: (snapshot, options) =>
          MovieModel.fromJson(snapshot.data() ?? {}),
      toFirestore: (movie, options) => {
        ...movie.toJson(),
        'addedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<void> addToWatchlist(MovieModel movie) async {
    final col = getWatchlistCollection();
    if (col == null || movie.id <= 0) return;
    await col.doc(movie.id.toString()).set(movie);
  }

  static Future<void> removeFromWatchlist(int movieId) async {
    final col = getWatchlistCollection();
    if (col == null || movieId <= 0) return;
    await col.doc(movieId.toString()).delete();
  }

  static Future<bool> isInWatchlist(int movieId) async {
    final col = getWatchlistCollection();
    if (col == null || movieId <= 0) return false;
    final doc = await col.doc(movieId.toString()).get();
    return doc.exists;
  }

  static Stream<List<MovieModel>> getWatchlistStream() async* {
    final col = getWatchlistCollection();
    if (col == null) {
      yield const [];
      return;
    }

    yield* col
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }
  static CollectionReference<MovieModel>? getHistoryCollection() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    return getUsersCollection()
        .doc(uid)
        .collection('history')
        .withConverter<MovieModel>(
      fromFirestore: (snapshot, options) =>
          MovieModel.fromJson(snapshot.data() ?? {}),
      toFirestore: (movie, options) => {
        ...movie.toJson(),
        'watchedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<void> addToHistory(MovieModel movie) async {
    final col = getHistoryCollection();
    if (col == null || movie.id <= 0) return;
    await col.doc(movie.id.toString()).set(movie);
  }

  static Stream<List<MovieModel>> getHistoryStream() async* {
    final col = getHistoryCollection();
    if (col == null) {
      yield const [];
      return;
    }

    yield* col
        .orderBy('watchedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }
  static Future<UserModel?> signInWithGoogle() async {
    try {
      debugPrint('GoogleSignIn: initializing...');
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(serverClientId: _webClientId);

      debugPrint('GoogleSignIn: opening account picker...');
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      debugPrint('GoogleSignIn: reading authentication...');
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Google Sign-In did not return an idToken.',
        );
      }

      debugPrint('GoogleSignIn: signing into FirebaseAuth...');
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final UserCredential userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      final User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        debugPrint('GoogleSignIn: Firebase user is null.');
        return null;
      }

      debugPrint('GoogleSignIn: checking Firestore user ${firebaseUser.uid}...');
      UserModel? existingUser = await getUser();
      if (existingUser == null) {
        final UserModel newUser = UserModel(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? '',
          phone: firebaseUser.phoneNumber ?? '',
          avatarId: 1,
        );
        await addUser(newUser);
        debugPrint('GoogleSignIn: created new Firestore user.');
        return newUser;
      }

      debugPrint('GoogleSignIn: loaded existing Firestore user.');
      return existingUser;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        debugPrint('GoogleSignIn: canceled by user.');
        return null;
      }
      debugPrint('GoogleSignInException: ${e.code} - ${e.description}');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('GoogleSignIn error: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }
}