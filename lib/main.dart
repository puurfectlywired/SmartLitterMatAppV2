
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

//themes
import 'theme/app_colours.dart';
import 'theme/theme_controller.dart';

//widgets
import 'widgets/auth_check.dart';

//other
import 'other/global_variables.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // LOAD SAVED THEME
  await ThemeController.loadTheme();

  // LOAD SAVED WEIGHT UNIT
  await loadWeightUnit();

  runApp(const MyApp());
}


//////////////////////////////////////////APP//////////////////////////////////////////
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,

      builder: (context, selectedTheme, child) {

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Puurfectly WIRED',

          // system by default
          themeMode: selectedTheme,

          // APP THEMES
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,

          home: const AuthCheck(),
        );
      },
    );
  }
}