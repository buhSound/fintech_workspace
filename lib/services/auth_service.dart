import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e){
      throw _mapFirebaseError(e.code);
    }
  }

  Future<User?> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e.code);
    }
  }

  Future<User?> signInWithGoogle() async{
    try {
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if(googleAuth.idToken == null){
        throw 'No se obtuvo el idTojken de Google, verifica el SHA-1';
      }
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      return userCredential.user;
    } on GoogleSignInException catch (e){
      if(e.code == GoogleSignInExceptionCode.canceled){
        return null; //el usuario cerro la ventana
      }
      throw 'Error: ${e.description ?? e.code.name}';
    } on FirebaseAuthException catch (e){
      throw _mapFirebaseError(e.code);
    }
  }

  //Envio de correo para recuperar la contraseña
  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e){
      throw _mapFirebaseError(e.code);
    }
  }

  //Cerrar sesion en todos lados
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_){
      //ignorara fallos de sign-in
    }
    await _firebaseAuth.signOut();
  }

  String _mapFirebaseError(String code){
    switch (code){
      case 'invalid-email':
        return 'El formato del correo no es valido';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o Contraseña incorrectos';
      case 'email-already-in-use':
        return 'Ya existe una cuenta regsitrada con este correo';
      case 'weak-password':
        return 'La constraseña debe contener al menos 6 caracteres';
      case 'user-disabled':
        return 'Esta cuenta ha sido baneada';
      case 'too-many-requests':
        return 'Demasiados intentos. Intente mas tarde';
      default:
        return 'Error de autenticacion ($code)';
    }
  }
}