import 'package:flutter/material.dart';

// WIDGETS
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/bottom_nav_bar.dart';


//////////////////////////////////////////WI-FI SETTINGS PAGE//////////////////////////////////////////
class WifiSettingsPage extends StatefulWidget {
  const WifiSettingsPage({super.key});

  @override
  State<WifiSettingsPage> createState() =>
      _WifiSettingsPageState();
}


//////////////////////////////////////////WI-FI SETTINGS STATE//////////////////////////////////////////
class _WifiSettingsPageState extends State<WifiSettingsPage> {

  //////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(

      backgroundColor: colors.surface,

      // APP BAR
      appBar: const MyAppBar(
        title: 'Wi-Fi Settings',
        showBackButton: true,
        showHamburgerMenu: true,
      ),

      endDrawer: const MyDrawer(),

      // PAGE CONTENT
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // WI-FI SETTINGS CONTENT
              // TODO: ADD WI-FI FUNCTIONALITY

            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 3,
      ),
    );
  }
}