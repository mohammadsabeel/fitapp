import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../../models/user_model.dart';

// Auth state class
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;

  AuthState({this.isLoading = false, this.user, this.error});

  AuthState copyWith({bool? isLoading, UserModel? user, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

// Auth provider
class AuthNotifier extends StateNotifier<AsyncValue<AuthState>> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthNotifier() : super(const AsyncValue.loading()) {
    _initializeAuth();
  }

  void _initializeAuth() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        try {
          final userDoc = await _firestore
              .collection('users')
              .doc(user.uid)
              .get();
          if (userDoc.exists) {
            final userData = UserModel.fromFirestore(userDoc);
            state = AsyncValue.data(AuthState(user: userData));
          } else {
            state = AsyncValue.data(AuthState());
          }
        } catch (e) {
          state = AsyncValue.error(e, StackTrace.current);
        }
      } else {
        state = AsyncValue.data(AuthState());
      }
    });
  }

  Future<void> login({
    required String email,
    required String password,
    required String role,
  }) async {
    state = const AsyncValue.loading();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists) {
          final userData = UserModel.fromFirestore(userDoc);

          // Check if the role matches
          if (userData.role != role) {
            await _auth.signOut();
            throw Exception('Invalid role for this account');
          }

          state = AsyncValue.data(AuthState(user: userData));
        } else {
          throw Exception('User data not found');
        }
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String role,
    Map<String, dynamic>? additionalData,
  }) async {
    state = const AsyncValue.loading();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userData = UserModel(
          id: userCredential.user!.uid,
          email: email,
          name: name,
          role: role,
          profilePictureUrl: '',
          isActive: true,
          createdAt: DateTime.now(),
          additionalData: additionalData ?? {},
        );

        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(userData.toFirestore());

        await userCredential.user!.updateDisplayName(name);

        state = AsyncValue.data(AuthState(user: userData));
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> loginWithGoogle({required String role}) async {
    state = const AsyncValue.loading();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        state = AsyncValue.data(AuthState());
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        UserModel userData;
        if (userDoc.exists) {
          userData = UserModel.fromFirestore(userDoc);

          // Check if the role matches
          if (userData.role != role) {
            await _auth.signOut();
            throw Exception('Invalid role for this account');
          }
        } else {
          // Create new user with Google data
          userData = UserModel(
            id: userCredential.user!.uid,
            email: userCredential.user!.email!,
            name: userCredential.user!.displayName ?? 'User',
            role: role,
            profilePictureUrl: userCredential.user!.photoURL ?? '',
            isActive: true,
            createdAt: DateTime.now(),
            additionalData: {},
          );

          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set(userData.toFirestore());
        }

        state = AsyncValue.data(AuthState(user: userData));
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> loginWithFacebook({required String role}) async {
    state = const AsyncValue.loading();

    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final OAuthCredential credential = FacebookAuthProvider.credential(
          result.accessToken!.tokenString,
        );

        final userCredential = await _auth.signInWithCredential(credential);

        if (userCredential.user != null) {
          final userDoc = await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .get();

          UserModel userData;
          if (userDoc.exists) {
            userData = UserModel.fromFirestore(userDoc);

            // Check if the role matches
            if (userData.role != role) {
              await _auth.signOut();
              throw Exception('Invalid role for this account');
            }
          } else {
            // Create new user with Facebook data
            userData = UserModel(
              id: userCredential.user!.uid,
              email: userCredential.user!.email!,
              name: userCredential.user!.displayName ?? 'User',
              role: role,
              profilePictureUrl: userCredential.user!.photoURL ?? '',
              isActive: true,
              createdAt: DateTime.now(),
              additionalData: {},
            );

            await _firestore
                .collection('users')
                .doc(userCredential.user!.uid)
                .set(userData.toFirestore());
          }

          state = AsyncValue.data(AuthState(user: userData));
        }
      } else {
        state = AsyncValue.data(AuthState());
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
      await FacebookAuth.instance.logOut();
      await _auth.signOut();
      state = AsyncValue.data(AuthState());
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateProfile({
    String? name,
    String? profilePictureUrl,
    Map<String, dynamic>? additionalData,
  }) async {
    final currentState = state.value;
    if (currentState?.user == null) return;

    state = const AsyncValue.loading();

    try {
      final updatedUser = currentState!.user!.copyWith(
        name: name,
        profilePictureUrl: profilePictureUrl,
        additionalData: additionalData,
      );

      await _firestore
          .collection('users')
          .doc(updatedUser.id)
          .update(updatedUser.toFirestore());

      if (name != null) {
        await _auth.currentUser?.updateDisplayName(name);
      }

      state = AsyncValue.data(AuthState(user: updatedUser));
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    }
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<AuthState>>(
  (ref) => AuthNotifier(),
);
