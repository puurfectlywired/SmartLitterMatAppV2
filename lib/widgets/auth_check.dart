import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

//pages
import '../views/welcome.dart';
import '../views/home.dart';

//services
import '../services/auth_service.dart';


//////////////////////////////////////////AUTH CHECK//////////////////////////////////////////
class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}


//////////////////////////////////////////AUTH CHECK STATE//////////////////////////////////////////
class _AuthCheckState extends State<AuthCheck> {

  final AuthService _authService = AuthService();

  late final Stream<User?> authStream;


  //////////////////////////////////////////INITIALIZE STREAM//////////////////////////////////////////
  @override
  void initState() {
    super.initState();

    authStream = _authService.authStateChanges;
  }


  //////////////////////////////////////////BUILD//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    return StreamBuilder<User?>(
      stream: authStream,

      builder: (context, snapshot) {

        // WAIT FOR FIREBASE AUTHENTICATION
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // USER IS LOGGED IN
        if (snapshot.hasData) {
          return const HomePage(
            title: 'Puurfectly WIRED',
          );
        }

        // USER IS NOT LOGGED IN
        return const WelcomePage();
      },
    );
  }
}