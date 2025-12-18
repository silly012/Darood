import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:email_otp/email_otp.dart';

class FirestoreService {
  FirebaseAuth _auth = FirebaseAuth.instance;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;
  EmailOTP myauth = EmailOTP();

  Future<UserCredential?> createAccount({
    required String emailAddress,
    required String password,
    required Function(String) errorCallback,
  }) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: emailAddress,
        password: password,
      );
      await _firestore.collection('users').add({
        'email_address': emailAddress,
        'uid': credential.user?.uid,
      });
      return credential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        errorCallback('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        errorCallback('The account already exists for that email.');
      } else {
        errorCallback('An error occurred: $e');
      }
      return null;
    } catch (e) {
      errorCallback('An error occurred: $e');
      return null;
    }
  }

  Future<UserCredential?> login({
    required String emailAddress,
    required String password,
    required Function(String) errorCallback,
  }) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: emailAddress,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        errorCallback('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        errorCallback('Wrong password provided for that user.');
      } else {
        errorCallback('An error occurred: $e');
      }
      return null;
    } catch (e) {
      errorCallback('An error occurred: $e');
      return null;
    }
  }

  Future<bool> isEmailInUse(String email) async {
    QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('users')
        .where('email_address', isEqualTo: email)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
