
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_litter_mat/views/profiles_user/registration/create_username.dart';
import 'dart:io';

//services
import '../services/auth_service.dart';

//widgets
import '../widgets/auth_check.dart';


////////////////////////////////////////////LOGIN PAGE//////////////////////////////////////////
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

///////////////////////////////////////////LOGIN PAGE//////////////////////////////////////////
class _LoginPageState extends State<LoginPage> {

  //controllers retrieve info from email/password text fields
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  //firebase authentication
  final AuthService _authService = AuthService();

  bool invalidLogin = false;
  bool isLoggingIn = false;
  bool passwordVisible = false;
  bool isResettingPassword = false;
  String errorMessage = 'Invalid email or password';

  // VALIDATE EMAIL FORMAT
  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.(com|ca)$',    //temp?? what about .yahoo?
      caseSensitive: false,
    );

  return emailRegex.hasMatch(email);
}


// LOGIN USING FIREBASE
Future<void> login() async {

  // PREVENT MULTIPLE LOGIN ATTEMPTS
  if (isLoggingIn) return;

  final input = emailController.text.trim();

  // VALIDATE EMAIL FIRST
  if (input.contains('@') && !isValidEmail(input)) {
    setState(() {
      invalidLogin = true;
      errorMessage = 'Please enter a valid email address';
    });
    return;
  }

  setState(() {
    isLoggingIn = true;
    invalidLogin = false;
  });

  try {

    // CHECK EMAIL AND PASSWORD WITH FIREBASE
    await _authService.loginUser(
      email: input,
      password: passwordController.text,
    );

    if (!mounted) return;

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

  } on FirebaseAuthException catch (e) {

    if (!mounted) return;

    setState(() {
      invalidLogin = true;

      if (e.code == 'network-request-failed') {
        errorMessage = 'No internet connection. Please check your connection and try again.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Please enter a valid email address';
      } else if (e.code == 'too-many-requests') {
        errorMessage = 'Too many attempts. Please try again later';
      } else {
        errorMessage = 'Invalid email or password';
      }
    });

  } on SocketException catch (e) {

    debugPrint('LOGIN NETWORK ERROR: $e');

    if (!mounted) return;

    setState(() {
      invalidLogin = true;
      errorMessage = 'No internet connection. Please check your connection and try again.';
    });

  } catch (e) {

    debugPrint('LOGIN ERROR: $e');

    if (!mounted) return;

    setState(() {
      invalidLogin = true;
      errorMessage = 'Unable to log in. Please try again';
    });

  } finally {

    if (mounted) {
      setState(() {
        isLoggingIn = false;
      });
    }
  }
}

  //////////////////////////////////////////FORGOT PASSWORD//////////////////////////////////////////
  Future<void> _forgotPassword() async {

    if (isLoggingIn || isResettingPassword) return;

    final email = emailController.text.trim();

    // VERIFY EMAIL ADDRESS HAS BEEN ENTERED
    if (email.isEmpty || !isValidEmail(email)) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a valid email address.',
          ),
        ),
      );

      return;
    }

    setState(() {
      isResettingPassword = true;
    });

    try {

      // SEND PASSWORD RESET EMAIL
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset email sent.',
          ),
        ),
      );

    } on FirebaseAuthException catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? 'Could not send reset email.',
          ),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isResettingPassword = false;
        });
      }
    }
  }

  //dispose controllers
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }


  ////////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Logo above title
              Image.asset(
                'assets/images/PUUR_v4.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                color: Theme.of(context).colorScheme.onSurface,

              ),

              SizedBox(height: 20),

              Text(
                'Welcome to a life with plenty of PUURs',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.normal,
                ),
              ),

              SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  // NEED AN ACCOUNT?
                  Text(
                    'Need an account?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                    ),
                  ),

                  SizedBox(width: 8),

                  // REGISTER BUTTON
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) =>
                              const CreateUsername(),
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Text(
                          'Register',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),

                        SizedBox(width: 6),

                        Icon(
                          Icons.arrow_forward,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),


              SizedBox(height: 100),

              //email field - chnage to accept either email or username later
              SizedBox(
                width: 300,
                child: TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              SizedBox(height: 30),

              
              // PASSWORD FIELD WITH EYE ICON
              SizedBox(
                width: 300,
                child: TextField(
                  controller: passwordController,
                  obscureText: !passwordVisible,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),

                    // EYE ICON
                    suffixIcon: IconButton(
                      icon: Icon(
                        passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),

                      onPressed: () {
                        setState(() {
                          passwordVisible = !passwordVisible;
                        });
                      },
                    ),
                  ),
                ),
              ),

              // FORGOT PASSWORD
              SizedBox(
                width: 300,

                child: Align(
                  alignment: Alignment.centerRight,

                  child: TextButton(
                    onPressed: isLoggingIn || isResettingPassword
                        ? null
                        : _forgotPassword,

                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              //invalid login message
              if (invalidLogin)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ),

              if (invalidLogin)
                const SizedBox(height: 30),
              
              // LOGIN BUTTON
              SizedBox(
                width: 300,
                child: ElevatedButton(
                  onPressed: isLoggingIn ? null : login,
                  child: Text(
                    isLoggingIn ? 'Logging In...' : 'Login',
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // CANCEL BUTTON
              SizedBox(
                width: 300,
                child: OutlinedButton(
                  onPressed: isLoggingIn
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        Theme.of(context).colorScheme.onSurfaceVariant,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
