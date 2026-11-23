import 'package:flutter/material.dart';

//widgets
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';

//////////////////////////////////////////SYSTEM SETUP PAGE//////////////////////////////////////////
class SystemSetupPage extends StatefulWidget {
  const SystemSetupPage({super.key});

  @override
  State<SystemSetupPage> createState() =>
      _SystemSetupPageState();
}


//////////////////////////////////////////SYSTEM SETUP STATE//////////////////////////////////////////
class _SystemSetupPageState extends State<SystemSetupPage> {

  //////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      // APP BAR
      appBar: const MyAppBar(
        title: 'System Setup',
        showBackButton: true,
      ),

      // DRAWER
      endDrawer: const MyDrawer(),

      // PAGE CONTENT
      body: const Center(
        child: Text(
          'System setup coming soon.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}