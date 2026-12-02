
import 'package:flutter/material.dart';
import 'dart:async';

// GLOBAL VARIABLES
import '../../other/global_variables.dart';

// THEME
import '../../theme/theme_controller.dart';

// PAGES
import 'account_overview.dart';
import '../../views/settings/system_setup.dart';

// services
import '../../services/power_service.dart';

// WIDGETS
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/selection_button.dart';


////////////////////////////////////////////SETTINGS PAGE//////////////////////////////////////////
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}


////////////////////////////////////////////SETTINGS PAGE STATE//////////////////////////////////////////
class _SettingsPageState extends State<SettingsPage> {

  ThemeMode selectedTheme = ThemeController.themeMode.value;

  //////////////////////////////////////////POWER CONTROL//////////////////////////////////////////
  bool isRequestingShutdown = false;

  String? shutdownStatus;
  String? shutdownError;

  StreamSubscription<String>? _shutdownSubscription;


  //////////////////////////////////////////CHANGE THEME//////////////////////////////////////////
  void changeTheme(ThemeMode newTheme) {
    setState(() {
      selectedTheme = newTheme;
    });
    ThemeController.setTheme(newTheme);
  }

  //////////////////////////////////////////CHANGE WEIGHT UNIT//////////////////////////////////////////
  Future<void> changeWeightUnit(String newUnit) async {
    await setWeightUnit(newUnit);
    if (!mounted) return;
    setState(() {});
  }

  ////////////////////////////////////////////INSTANT NAVIGATION//////////////////////////////////////////
  void navigateTo(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }


  //////////////////////////////////////////CONFIRM SHUTDOWN//////////////////////////////////////////
  Future<void> _confirmShutdown() async {

    if (isRequestingShutdown) return;

    final colors = Theme.of(context).colorScheme;

    final bool? confirmed = await showDialog<bool>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        backgroundColor: colors.surfaceContainerHigh,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        icon: Icon(
          Icons.power_settings_new_rounded,
          color: colors.primary,
          size: 40,
        ),

        title: const Text(
          'Shut Down Litter Mat?',
          textAlign: TextAlign.center,
        ),

        content: Text(
          'All monitoring will stop when the litter mat '
          'is shut down. You will need to manually power '
          'it on to resume monitoring.\n\n'
          'Allow approximately _ minutes for shutdown '
          'and blah blah ',
          // 'off before unplugging the mat.',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 14,
            color: colors.onSurfaceVariant,
          ),
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          // CANCEL SHUTDOWN
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          // CONFIRM SHUTDOWN
          ElevatedButton(

            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),

            child: const Text('Shut Down'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    await _requestShutdown();
  }

  //////////////////////////////////////////REQUEST LITTER MAT SHUTDOWN//////////////////////////////////////////
  Future<void> _requestShutdown() async {

    // PREVENT MULTIPLE SHUTDOWN REQUESTS
    if (isRequestingShutdown) return;

    setState(() {
      isRequestingShutdown = true;
      shutdownStatus = 'sending';
      shutdownError = null;
    });

    try {

      // CANCEL ANY PREVIOUS STATUS LISTENER
      await _shutdownSubscription?.cancel();

      if (!mounted) return;

      // SEND SHUTDOWN COMMAND TO FIRESTORE
      final requestId = await PowerService.requestShutdown();

      if (!mounted) return;

      setState(() {
        shutdownStatus = 'pending';
      });

      // LISTEN FOR RESPONSE FROM RASPBERRY PI
      _shutdownSubscription =
          PowerService.watchShutdownStatus(requestId).listen(

        (status) {

          if (!mounted) return;

          setState(() {

            shutdownStatus = status;

            // ALLOW ANOTHER REQUEST IF SHUTDOWN WAS REJECTED
            if (status == 'failed' || status == 'rejected') {

              isRequestingShutdown = false;

              shutdownError = status == 'failed'
                  ? 'The litter mat was unable to shut down.'
                  : 'The shutdown request was rejected.';
            }
          });

          // SHUTDOWN ACCEPTED BY RASPBERRY PI
          if (status == 'shutting_down') {

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'The litter mat is shutting down. '
                  'Allow approximately 3 minutes before '
                  'checking that it has powered off.',
                ),
                duration: Duration(seconds: 8),
              ),
            );
          }

          // SHUTDOWN FAILED OR REJECTED
          if (status == 'failed' || status == 'rejected') {

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(shutdownError!),
              ),
            );
          }
        },

        onError: (error) {

          debugPrint('SHUTDOWN STATUS ERROR: $error');

          if (!mounted) return;

          setState(() {
            shutdownError =
                'Unable to verify shutdown status. '
                'Check the litter mat before trying again.';
          });

          // KEEP BUTTON DISABLED BECAUSE THE REQUEST
          // MAY ALREADY HAVE BEEN ACCEPTED BY THE PI
        },
      );

    } catch (e) {

      debugPrint('SHUTDOWN REQUEST ERROR: $e');

      if (!mounted) return;

      setState(() {
        shutdownStatus = 'request_error';

        shutdownError =
            'Unable to confirm that the shutdown request '
            'was sent. Check your internet connection '
            'and the litter mat before trying again.';

        // KEEP BUTTON DISABLED IF DELIVERY IS UNCERTAIN
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(shutdownError!),
        ),
      );
    }
  }

  // DISPOSE
  @override
  void dispose() {

    _shutdownSubscription?.cancel();

    super.dispose();
  }

  ////////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: const MyAppBar(
        title: 'Settings',
        showBackButton: true,
        showHamburgerMenu: true,
      ),

      endDrawer: const MyDrawer(),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              ////////////////////////////////////////////APPEARANCE//////////////////////////////////////////
              _sectionHeading('Appearance'),

              const SizedBox(height: 20),

              _settingsContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'App Theme',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // APP THEME SELECTION
                    Row(
                      children: [

                        Expanded(
                          child: SelectionButton(
                            label: 'Light',
                            selected: selectedTheme == ThemeMode.light,
                            onPressed: () {
                              changeTheme(ThemeMode.light);
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: SelectionButton(
                            label: 'Dark',
                            selected: selectedTheme == ThemeMode.dark,
                            onPressed: () {
                              changeTheme(ThemeMode.dark);
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: SelectionButton(
                            label: 'System',
                            selected: selectedTheme == ThemeMode.system,
                            onPressed: () {
                              changeTheme(ThemeMode.system);
                            },
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 40),

              ////////////////////////////////////////////MEASUREMENTS//////////////////////////////////////////
              _sectionHeading('Measurements'),

              const SizedBox(height: 20),

              _settingsContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'Weight Units',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // WEIGHT UNIT SELECTION
                    Row(
                      children: [

                        Expanded(
                          child: SelectionButton(
                            label: 'Pounds',
                            selected: weightUnit == 'lb',

                            onPressed: () {
                              changeWeightUnit('lb');
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: SelectionButton(
                            label: 'Kilograms',
                            selected: weightUnit == 'kg',

                            onPressed: () {
                              changeWeightUnit('kg');
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: SelectionButton(
                            label: 'Grams',
                            selected: weightUnit == 'g',

                            onPressed: () {
                              changeWeightUnit('g');
                            },
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 40),

              ////////////////////////////////////////////SETUP//////////////////////////////////////////
              _sectionHeading('System Setup'),

              const SizedBox(height: 20),

              _settingsContainer(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,

                  leading: Icon(
                    Icons.tune,
                    color: Theme.of(context).colorScheme.primary,
                  ),

                  title: const Text(
                    'Set up your Smart Mat',
                    style: TextStyle(fontSize: 16),
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: () {
                    navigateTo(
                      const SystemSetupPage(),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              // ////////////////////////////////////////////WI-FI//////////////////////////////////////////
              // _sectionHeading('Wi-Fi'),

              // const SizedBox(height: 20),

              // _settingsContainer(
              //   child: ListTile(
              //     contentPadding: EdgeInsets.zero,

              //     leading: Icon(
              //       Icons.wifi,
              //       color: Theme.of(context).colorScheme.primary,
              //     ),

              //     title: const Text(
              //       'Wi-Fi Setup',
              //       style: TextStyle(fontSize: 16),
              //     ),

              //     trailing: const Icon(
              //       Icons.chevron_right,
              //     ),

              //     onTap: () {
              //       navigateTo(
              //         const WifiSettingsPage(),
              //       );
              //     },
              //   ),
              // ),

              // const SizedBox(height: 40),

              ////////////////////////////////////////////ACCOUNT//////////////////////////////////////////
              _sectionHeading('Account'),

              const SizedBox(height: 20),

              _settingsContainer(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,

                  leading: Icon(
                    Icons.person_outline,
                    color: Theme.of(context).colorScheme.primary,
                  ),

                  title: const Text(
                    'Account Overview',
                    style: TextStyle(fontSize: 16),
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: () {
                    navigateTo(
                      const AccountOverviewPage(),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              ////////////////////////////////////////////POWER//////////////////////////////////////////
              _sectionHeading('Power'),

              const SizedBox(height: 20),

              _buildShutdownButton(),

              const SizedBox(height: 12),

              _buildShutdownStatus(),

              const SizedBox(height: 40),

            ],
          ),
        ),
      ),

      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 3,
      ),
    );
  }


  ////////////////////////////////////////////SECTION HEADING//////////////////////////////////////////
  Widget _sectionHeading(String title) {

    return Row(
      children: [

        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(width: 15),

        const Expanded(
          child: Divider(thickness: 1),
        ),

      ],
    );
  }


  ////////////////////////////////////////////SETTINGS CONTAINER//////////////////////////////////////////
  Widget _settingsContainer({
    required Widget child,
  }) {

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),

      child: child,
    );
  }

  //////////////////////////////////////////SHUTDOWN BUTTON//////////////////////////////////////////
  Widget _buildShutdownButton() {

    final colors = Theme.of(context).colorScheme;

    return SizedBox(

      width: double.infinity,
      height: 60,

      child: OutlinedButton.icon(

        onPressed: isRequestingShutdown
            ? null
            : _confirmShutdown,

        icon: Icon(
          Icons.power_settings_new_rounded,
          size: 24,
        ),

        label: Text(
          isRequestingShutdown
              ? shutdownStatus == 'shutting_down'
                  ? 'Shutting Down...'
                  : shutdownStatus == 'request_error'
                      ? 'Shutdown Status Unknown'
                      : 'Shutdown Requested...'
              : 'Shut Down Litter Mat',

          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,

          disabledForegroundColor:
              colors.onSurfaceVariant,

          side: BorderSide(
            color: isRequestingShutdown
                ? colors.outlineVariant
                : colors.primary,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////SHUTDOWN STATUS//////////////////////////////////////////
  Widget _buildShutdownStatus() {

    final colors = Theme.of(context).colorScheme;

    String message =
        'Safely shut down your Smart Mat before '
        'disconnecting its power supply.';

    Color messageColor = colors.onSurfaceVariant;

    bool showProgress = false;


    // SENDING REQUEST TO FIRESTORE
    if (shutdownStatus == 'sending') {

      message = 'Sending shutdown request...';

      showProgress = true;
    }


    // WAITING FOR RESPONSE FROM RASPBERRY PI
    if (shutdownStatus == 'pending') {

      message =
          'Shutdown requested. Waiting for a response '
          'from the litter mat.';

      showProgress = true;
    }


    // RASPBERRY PI HAS ACCEPTED SHUTDOWN REQUEST
    if (shutdownStatus == 'shutting_down') {

      message =
          'The litter mat is shutting down.\n\n'
          'Allow approximately 3 minutes and confirm '
          'that the Raspberry Pi has powered off '
          'before unplugging the mat.';

      messageColor = colors.primary;
    }


    // ERROR MESSAGE
    if (shutdownError != null) {

      message = shutdownError!;

      messageColor = colors.error;

      showProgress = false;
    }

    return Padding(

      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),

      child: Column(

        children: [

          if (showProgress) ...[

            const SizedBox(height: 5),

            const SizedBox(
              width: 22,
              height: 22,

              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),

            const SizedBox(height: 15),
          ],

          Text(
            message,

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: messageColor,
            ),
          ),
        ],
      ),
    );
  }


}
