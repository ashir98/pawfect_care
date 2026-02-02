import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawfect_care/models/user_model.dart';


class AuthService {
  // instances
  FirebaseAuth _auth =  FirebaseAuth.instance;
  FirebaseFirestore _database = FirebaseFirestore.instance;



  // methods
  Future<UserModel?> register(
    String name,
    String email,
    String phone,
    String password,
    String role
  )async{

    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);

      // upload user data to firestore
      UserModel userData = UserModel(
        id: _auth.currentUser!.uid,
        name: name, 
        email: email,
        phone: phone,
        role: role,
        createdAt: DateTime.timestamp()
      );

      await _database
      .collection('users')
      .doc(_auth.currentUser!.uid)
      .set(userData.toMap());

      return userData;

    } on FirebaseException catch (e) {
      throw e.message ?? "Something went wrong";
    }
    
  }








  Future<UserModel?> login(
    String email,
    String password,
  )async{
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      DocumentSnapshot<Map<String, dynamic>> user = await _database.collection('users').doc(_auth.currentUser!.uid).get();
      return UserModel.fromMap(  user.data() as Map<String, dynamic>);
    } on FirebaseException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }


  Future<void> logout()async{
    try {
      await _auth.signOut();
    } on FirebaseException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }




  // services/auth_service.dart - Add this method
Future<void> resetPassword(String email) async {
  try {
    await _auth.sendPasswordResetEmail(email: email);
  } on FirebaseException catch (e) {
    throw e.message ?? "Failed to send password reset email";
  }
}





  Future<UserModel?> getUserData()async{
    try {
      var userDoc = await _database.collection('users').doc(_auth.currentUser!.uid).get();
      return UserModel.fromMap( userDoc.data() as Map<String,dynamic>   );
    } on FirebaseException catch (e) {
      throw e.message ?? "something went wrong";
    }
  }
  
}