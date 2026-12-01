import 'package:flutter/material.dart';

//models
import '../../../models/user_registration_model.dart';

//widgets
import '../../../widgets/auth_check.dart';


////////////////////////////////////////////START JOURNEY PAGE//////////////////////////////////////////
class StartJourney extends StatelessWidget {
  const StartJourney({super.key, required this.user});

  final UserRegistration user;

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Welcome to',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 40),
            ),

            Image.asset(
              'assets/images/PUUR_v4.png',
              width: 100,
              height: 100,
              fit: BoxFit.contain,
            ),

            SizedBox(height: 10),

            Text(
              'Nice to meet you ${user.firstName}!',
              style: TextStyle(fontSize: 15),
            ),

            SizedBox(height: 100),

            // START YOUR JOURNEY BUTTON
            SizedBox(
              width: 300,
              height: 50,

              child: ElevatedButton(
                onPressed: () {
                  // RETURN TO AUTH CHECK
                  Navigator.pushAndRemoveUntil(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          const AuthCheck(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                    (route) => false,
                  );
                },

                child: const Text('Start Your Journey'),
              ),
            ),

          ],
        ),
      ),
    );
  }
}