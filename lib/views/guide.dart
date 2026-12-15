import 'package:flutter/material.dart';

//other
import 'package:url_launcher/url_launcher.dart';

//pages
import 'settings/settings.dart';
import 'settings/system_setup.dart';
import 'profiles_cat/general/all_cat_profiles.dart';
import 'alerts/active_alerts.dart';
import 'history/report_history.dart';

//widgets
import '../widgets/app_bar.dart';
import '../widgets/drawer.dart';
import '../widgets/bottom_nav_bar.dart';


//////////////////////////////////////////GUIDE PAGE//////////////////////////////////////////
class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}


//////////////////////////////////////////GUIDE PAGE STATE//////////////////////////////////////////
class _GuidePageState extends State<GuidePage> {

  //////////////////////////////////////////CONTACT SUPPORT//////////////////////////////////////////
  Future<void> _contactSupport() async {

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'puurfectlywired@gmail.com',
      query: 'subject=${Uri.encodeComponent('PUUR Support Request')}',
    );

    try {

      if (await launchUrl(emailUri)) return;

    } catch (e) {

      debugPrint('ERROR OPENING EMAIL: $e');
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to open email application.'),
      ),
    );
  }

  //////////////////////////////////////////NAVIGATE TO PAGE//////////////////////////////////////////
  void _openPage(Widget page) {

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) => page,

        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }


  //////////////////////////////////////////GUIDE TEXT//////////////////////////////////////////
  Widget _guideText(String text) {

    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          height: 1.5,
          color: colors.onSurface,
        ),
      ),
    );
  }


  //////////////////////////////////////////GUIDE LINK//////////////////////////////////////////
  Widget _guideLink({
    required String title,
    required Widget page,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,

      child: InkWell(
        onTap: () => _openPage(page),

        borderRadius: BorderRadius.circular(5),

        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 5,
          ),

          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
        ),
      ),
    );
  }


  //////////////////////////////////////////GUIDE CARD//////////////////////////////////////////
  Widget _guideCard({
    required String title,
    required List<Widget> children,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // CARD TITLE
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),

          const SizedBox(height: 12),

          ...children,
        ],
      ),
    );
  }


  //////////////////////////////////////////SECTION TITLE//////////////////////////////////////////
  Widget _sectionTitle(String title) {

    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(
        top: 15,
        bottom: 15,
        left: 5,
      ),

      child: Text(
        title,
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.bold,
          color: colors.onSurface,
        ),
      ),
    );
  }


  //////////////////////////////////////////GUIDE NOTE//////////////////////////////////////////
  Widget _guideNote(String text) {

    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: colors.primary,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }


  //////////////////////////////////////////LED STATUS ROW//////////////////////////////////////////
  Widget _ledStatus({
    required Color color,
    required String title,
    required String description,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),

      child: Row(
        children: [

          Container(
            width: 15,
            height: 15,

            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  //////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: const MyAppBar(
        title: 'User Guide',
        showBackButton: false,
        showHamburgerMenu: true,
      ),

      endDrawer: const MyDrawer(),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            //////////////////////////////////////////INTRODUCTION//////////////////////////////////////////

            _guideText(
              'Welcome to PUUR! This guide will help you '
              'set up your Smart Litter Mat, manage your '
              'cats’ profiles, understand their daily '
              'activity and maintain your system.',
            ),


            //////////////////////////////////////////SYSTEM SETUP//////////////////////////////////////////

            _sectionTitle('Getting Started'),

            // BEFORE SETUP
            _guideCard(
              title: 'Before You Begin',
              children: [

                _guideText(
                  'Before setting up your Smart Litter Mat, '
                  'ensure you have the following:',
                ),

                _guideText(
                  '• Smart Litter Mat\n'
                  '• 5.1 V, 3 A USB-C power adapter\n'
                  '• Compatible Bluetooth tracking tags\n'
                  '• Breakaway collars for each cat\n'
                  '• Reliable Wi-Fi connection\n'
                  '• Access to the PUUR application',
                ),

                _guideNote(
                  'Inspect the mat, enclosure and power cable '
                  'for damage before connecting power. Do not '
                  'use the system if electrical components '
                  'are exposed.',
                ),
              ],
            ),

            // POSITIONING
            _guideCard(
              title: '1. Position Your Smart Mat',
              children: [

                _guideText(
                  'Place the Smart Litter Mat directly in '
                  'front of your existing litter box.',
                ),

                _guideText(
                  '• Use a hard, dry and level floor.\n'
                  '• Ensure all four feet are evenly supported.\n'
                  '• Keep the camera and ventilation openings clear.\n'
                  '• Ensure the litter box does not rest on the mat.\n'
                  '• Avoid placing the mat on rugs or carpets.',
                ),
              ],
            ),

            // POWER
            _guideCard(
              title: '2. Connect Power',
              children: [

                _guideText(
                  'Connect the supplied 5.1 V, 3 A USB-C '
                  'power adapter to the Smart Litter Mat. '
                  'The system will start automatically.',
                ),

                _guideText(
                  'Keep the surface empty during startup '
                  'and route the power cable away from '
                  'walking paths and areas where pets may '
                  'chew it.',
                ),

                _guideNote(
                  'The ammonia sensor requires at least '
                  'four hours of continuous power before '
                  'initial calibration. You can complete '
                  'the remaining setup steps during this time.',
                ),
              ],
            ),

            // WIFI
            _guideCard(
              title: '3. Connect to Wi-Fi',
              children: [

                _guideText(
                  'The Smart Litter Mat requires an internet '
                  'connection to transfer activity records '
                  'to PUUR.',
                ),

                _guideText(
                  '1. Open your phone’s Wi-Fi settings.\n'
                  '2. Connect to PUUR-Mat-Setup.\n'
                  '3. Return to PUUR and open Wi-Fi Setup.\n'
                  '4. Enter your home Wi-Fi details.\n'
                  '5. Reconnect your phone to your home Wi-Fi.',
                ),

                _guideLink(
                  title: 'Open System Setup',
                  page: const SystemSetupPage(),
                ),

                _guideNote(
                  'It is normal for the setup hotspot to '
                  'display a no internet connection message. '
                  'The hotspot will disconnect automatically '
                  'once the mat connects to your home network.',
                ),
              ],
            ),

            // AMMONIA CALIBRATION
            _guideCard(
              title: '4. Calibrate the Ammonia Sensor',
              children: [

                _guideText(
                  'After the initial four-hour warm-up period, '
                  'the ammonia sensor must be calibrated.',
                ),

                _guideText(
                  '1. Ensure the litter box is clean.\n'
                  '2. Ensure the surrounding area is ventilated.\n'
                  '3. Open System Setup.\n'
                  '4. Locate Initial Calibration.\n'
                  '5. Select Calibrate Ammonia Sensor and confirm.',
                ),

                _guideLink(
                  title: 'Calibrate Ammonia Sensor',
                  page: const SystemSetupPage(),
                ),

                _guideNote(
                  'Calibration takes approximately 15 minutes. '
                  'Keep the mat connected to power and do not '
                  'rely on ammonia readings until calibration '
                  'is complete.',
                ),
              ],
            ),

            // CREATE CAT PROFILES
            _guideCard(
              title: '5. Create Cat Profiles',
              children: [

                _guideText(
                  'Create a separate profile for each cat '
                  'in your household to keep their weight '
                  'and activity records organized.',
                ),

                _guideText(
                  '1. Open Cats.\n'
                  '2. Select Create a Cat Profile.\n'
                  '3. Enter your cat’s information.\n'
                  '4. Add a profile photo if desired.\n'
                  '5. Review the information and create the profile.',
                ),

                _guideLink(
                  title: 'Create a Cat Profile',
                  page: const ProfilesPage(),
                ),
              ],
            ),

            // BLE PAIRING
            _guideCard(
              title: '6. Pair a Bluetooth Tracking Tag',
              children: [

                _guideText(
                  'Assign an individual Bluetooth tracking '
                  'tag to each cat to assist the system '
                  'with identification.',
                ),

                _guideText(
                  '1. Open your cat’s profile.\n'
                  '2. Tap the Unpaired button.\n'
                  '3. Ensure the tag is powered on and nearby.\n'
                  '4. Select Scan for Tags.\n'
                  '5. Select the appropriate tag.\n'
                  '6. Select Pair Selected Tag.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),

                _guideNote(
                  'Always attach tracking tags to properly '
                  'fitted breakaway collars. Ensure the tag '
                  'does not restrict your cat’s movement.',
                ),
              ],
            ),


            //////////////////////////////////////////LED INDICATORS//////////////////////////////////////////

            _sectionTitle('System Status'),

            _guideCard(
              title: 'LED Status Indicators',
              children: [

                _guideText(
                  'The LED on the front of your Smart Litter '
                  'Mat indicates its current operating status.',
                ),

                _ledStatus(
                  color: Colors.green,
                  title: 'Solid Green',
                  description: 'Normal operation',
                ),

                _ledStatus(
                  color: Colors.red,
                  title: 'Solid Red',
                  description: 'Elevated ammonia reading',
                ),

                _ledStatus(
                  color: Colors.blue,
                  title: 'Flashing Blue',
                  description: 'Bluetooth tag pairing mode',
                ),

                _ledStatus(
                  color: Colors.blue,
                  title: 'Solid Blue',
                  description: 'Bluetooth tag paired successfully',
                ),

                _ledStatus(
                  color: Colors.red,
                  title: 'Flashing Red',
                  description: 'System fault',
                ),

                _guideNote(
                  'If the indicator flashes red, check the '
                  'power supply and network connection.',
                ),
              ],
            ),


            //////////////////////////////////////////USING PUUR//////////////////////////////////////////

            _sectionTitle('Using PUUR'),

            // MANAGING PROFILES
            _guideCard(
              title: 'Managing Cat Profiles',
              children: [

                _guideText(
                  'Open a cat’s profile to view their '
                  'information, latest weight, litter box '
                  'activity and Bluetooth tag status.',
                ),

                _guideText(
                  'Select Edit Profile to update their '
                  'information or profile photo. To replace '
                  'a tracking tag, open the pairing page '
                  'and unpair the existing tag before '
                  'pairing a new one.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),
              ],
            ),

            // CAT IDENTITY
            _guideCard(
              title: 'Confirming Cat Identity',
              children: [

                _guideText(
                  'When the system is uncertain about a '
                  'cat’s identity, PUUR may request '
                  'manual confirmation.',
                ),

                _guideText(
                  '1. Open Alerts and select Confirm Cat.\n'
                  '2. Review the suggested cat and image.\n'
                  '3. Verify the cat’s identity.\n'
                  '4. Confirm the correct cat.',
                ),

                _guideText(
                  'Once confirmed, the recorded weight '
                  'and litter box visit will be added to '
                  'the appropriate cat’s profile.',
                ),

                _guideLink(
                  title: 'View Alerts',
                  page: const AlertsPage(),
                ),
              ],
            ),

            // HEALTH MONITORING
            _guideCard(
              title: 'Monitoring Your Cat’s Health',
              children: [

                _guideText(
                  'Your cat’s profile displays recorded '
                  'weight measurements and litter box '
                  'activity over time.',
                ),

                _guideText(
                  'Use the Weight Trend and Litter Box '
                  'Visits graphs to observe changes in '
                  'your cat’s daily routines.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),

                _guideNote(
                  'Individual weight measurements may vary '
                  'depending on your cat’s movement and '
                  'position. Review multiple measurements '
                  'and longer-term trends.',
                ),
              ],
            ),

            // HEALTH ALERTS
            _guideCard(
              title: 'Responding to Health Alerts',
              children: [

                _guideText(
                  'PUUR generates alerts when changes '
                  'in recorded weight or litter box visit '
                  'frequency are detected.',
                ),

                _guideText(
                  '1. Open Alerts.\n'
                  '2. Locate the relevant cat.\n'
                  '3. Review the alert information.\n'
                  '4. Select Acknowledge to move the alert '
                  'to your alert history.',
                ),

                _guideLink(
                  title: 'View Active Alerts',
                  page: const AlertsPage(),
                ),

                _guideNote(
                  'Acknowledging an alert does not resolve '
                  'an underlying health condition. Contact '
                  'a veterinarian if you notice concerning '
                  'changes in your cat’s health or behaviour.',
                ),
              ],
            ),

            // HEALTH REPORTS
            _guideCard(
              title: 'Generating Health Reports',
              children: [

                _guideText(
                  'Health reports summarize your cat’s '
                  'recorded weight, litter box activity '
                  'and health alerts over a selected period.',
                ),

                _guideText(
                  '1. Open your cat’s profile.\n'
                  '2. Select Generate Report.\n'
                  '3. Choose a date range.\n'
                  '4. Review the generated report.\n'
                  '5. Save the report or export it as a PDF.',
                ),

                _guideLink(
                  title: 'Generate a Health Report',
                  page: const ProfilesPage(),
                ),

                _guideLink(
                  title: 'View Previous Reports',
                  page: const ReportHistoryPage(),
                ),
              ],
            ),

            // SETTINGS
            _guideCard(
              title: 'Personalizing PUUR',
              children: [

                _guideText(
                  'Use the Settings page to customize '
                  'your application experience and '
                  'manage your Smart Litter Mat.',
                ),

                _guideText(
                  '• Change the application appearance.\n'
                  '• Select your preferred weight units.\n'
                  '• Manage Wi-Fi and sensor calibration.\n'
                  '• Access account management options.\n'
                  '• Safely shut down your Smart Litter Mat.',
                ),

                _guideLink(
                  title: 'Open Settings',
                  page: const SettingsPage(),
                ),
              ],
            ),


            //////////////////////////////////////////CLEANING AND MAINTENANCE//////////////////////////////////////////

            _sectionTitle('Cleaning & Maintenance'),

            // CLEANING ALERTS
            _guideCard(
              title: 'Responding to Cleaning Alerts',
              children: [

                _guideText(
                  'The Smart Litter Mat monitors ammonia '
                  'near the litter box and may generate '
                  'a cleaning alert when elevated levels '
                  'are detected.',
                ),

                _guideText(
                  '1. Open Alerts.\n'
                  '2. Locate the Time to freshen up! alert.\n'
                  '3. Clean the litter box.\n'
                  '4. Tap the alert and select Yes, Cleaned.',
                ),

                _guideLink(
                  title: 'View Cleaning Alerts',
                  page: const AlertsPage(),
                ),

                _guideNote(
                  'Confirming that the litter box has been '
                  'cleaned requests a new ammonia calibration. '
                  'Allow approximately 15 minutes for '
                  'calibration to complete.',
                ),
              ],
            ),

            // CLEANING THE MAT
            _guideCard(
              title: 'Cleaning Your Smart Mat',
              children: [

                _guideText(
                  'The removable honeycomb surface collects '
                  'stray litter and can be removed for '
                  'routine cleaning.',
                ),

                _guideText(
                  '1. Safely shut down and unplug the mat.\n'
                  '2. Remove the flexible top.\n'
                  '3. Empty any trapped litter.\n'
                  '4. Wipe the removable top with a damp cloth.\n'
                  '5. Allow the top to dry completely.\n'
                  '6. Refit the top and reconnect power.',
                ),

                _guideText(
                  'Clean the enclosure using a dry cloth '
                  'or soft, dry brush.',
                ),

                _guideNote(
                  'Never clean the mat while it is powered. '
                  'Do not immerse the enclosure, spray '
                  'cleaning products directly onto it or '
                  'allow liquid to enter any openings.',
                ),
              ],
            ),

            // MAINTENANCE
            _guideCard(
              title: 'Routine Maintenance',
              children: [

                _guideText(
                  'Daily: Remove accumulated litter and '
                  'inspect the surrounding area.',
                ),

                _guideText(
                  'Weekly: Clean the removable surface and '
                  'inspect the camera and ventilation openings.',
                ),

                _guideText(
                  'Monthly: Inspect the power cable, '
                  'enclosure, load cell feet and tracking tags.',
                ),

                _guideText(
                  'As needed: Replace tracking tag batteries '
                  'and remove accumulated dust or debris.',
                ),
              ],
            ),

            // SHUTDOWN
            _guideCard(
              title: 'Safely Shutting Down',
              children: [

                _guideText(
                  'Always shut down the Smart Litter Mat '
                  'through PUUR before disconnecting power '
                  'during normal operation.',
                ),

                _guideText(
                  '1. Open Settings.\n'
                  '2. Scroll to the Power section.\n'
                  '3. Select Shut Down Litter Mat.\n'
                  '4. Confirm the shutdown request.\n'
                  '5. Allow approximately three minutes and '
                  'verify that the Raspberry Pi has powered off '
                  'before disconnecting power.',
                ),

                _guideLink(
                  title: 'Open Power Settings',
                  page: const SettingsPage(),
                ),

                _guideNote(
                  'Unexpected power loss may interrupt data '
                  'processing or damage stored system files. '
                  'If an electrical hazard occurs, disconnect '
                  'power immediately if safe to do so.',
                ),
              ],
            ),

            // RESTARTING
            _guideCard(
              title: 'Restarting Your Smart Mat',
              children: [

                _guideText(
                  'Reconnect the power adapter with the '
                  'surface of the mat empty. The system '
                  'will start automatically and attempt '
                  'to reconnect to its saved Wi-Fi network.',
                ),

                _guideText(
                  'Once startup is complete, verify that '
                  'new activity records appear in PUUR.',
                ),
              ],
            ),


            //////////////////////////////////////////TROUBLESHOOTING//////////////////////////////////////////

            _sectionTitle('Troubleshooting'),

            _guideCard(
              title: 'Connection Issues',
              children: [

                _guideText(
                  'If the mat is not connecting to Wi-Fi, '
                  'check your router, network range and '
                  'Wi-Fi credentials.',
                ),

                _guideText(
                  'If your network name or password has '
                  'changed, safely restart the system and '
                  'repeat the Wi-Fi setup procedure.',
                ),

                _guideLink(
                  title: 'Open System Setup',
                  page: const SystemSetupPage(),
                ),
              ],
            ),

            _guideCard(
              title: 'Incorrect Weight Measurements',
              children: [

                _guideText(
                  'Ensure the mat is positioned on a hard, '
                  'level floor and that all four feet are '
                  'evenly supported.',
                ),

                _guideText(
                  'Remove accumulated debris and ensure '
                  'the mat is not touching the litter box '
                  'or surrounding furniture. Compare '
                  'multiple readings rather than relying '
                  'on a single measurement.',
                ),
              ],
            ),

            _guideCard(
              title: 'Cat Identification Issues',
              children: [

                _guideText(
                  'If the wrong cat is identified, check '
                  'that each tracking tag is assigned to '
                  'the correct cat profile.',
                ),

                _guideText(
                  'Ensure the camera is unobstructed, '
                  'lighting is adequate and the tracking '
                  'tags have sufficient battery power.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),
              ],
            ),

            _guideCard(
              title: 'Unexpected Ammonia Readings',
              children: [

                _guideText(
                  'Ensure the sensor has completed its '
                  'initial warm-up and calibration.',
                ),

                _guideText(
                  'Maintain adequate ventilation and keep '
                  'cleaning products and sprays away from '
                  'the sensor. Allow readings to stabilize '
                  'after cleaning or calibration.',
                ),

                _guideLink(
                  title: 'Open System Setup',
                  page: const SystemSetupPage(),
                ),
              ],
            ),


            //////////////////////////////////////////IMPORTANT INFORMATION//////////////////////////////////////////

            _sectionTitle('Important Information'),

            _guideCard(
              title: 'Safety Information',
              children: [

                _guideText(
                  '• Keep the mat indoors and dry.\n'
                  '• Use only the recommended power adapter.\n'
                  '• Keep ventilation openings unobstructed.\n'
                  '• Do not stand or place heavy objects on the mat.\n'
                  '• Do not modify internal electronics.\n'
                  '• Keep loose batteries away from pets and children.',
                ),

                _guideNote(
                  'Stop using the system immediately if '
                  'you notice unusual heat, smoke, a burning '
                  'smell or exposed electrical components. '
                  'Disconnect power if safe to do so.',
                ),
              ],
            ),

            _guideCard(
              title: 'Health Monitoring Disclaimer',
              children: [

                _guideText(
                  'The Smart Litter Mat provides supplementary '
                  'information about your cat’s recorded '
                  'weight and litter box activity.',
                ),

                _guideText(
                  'The system does not diagnose medical '
                  'conditions, replace veterinary examinations, '
                  'guarantee identification of every cat or '
                  'verify that surrounding air is safe.',
                ),

                _guideText(
                  'Continue your regular litter box cleaning '
                  'routine and consult a veterinarian if '
                  'you notice concerning changes in your '
                  'cat’s health or behaviour.',
                ),
              ],
            ),

            _guideCard(
              title: 'Privacy & Data',
              children: [

                _guideText(
                  'PUUR uses Firebase to store and retrieve '
                  'activity records associated with your '
                  'account and cat profiles.',
                ),

                _guideText(
                  'Keep your account credentials secure '
                  'and position the Smart Litter Mat so '
                  'its camera can observe your cats without '
                  'unnecessarily capturing private household areas.',
                ),
              ],
            ),

            _guideCard(
              title: 'Need Help?',
              children: [

                _guideText(
                  'For assistance with installation, '
                  'operation or maintenance, contact '
                  'the Puurfectly Wired team.',
                ),

                InkWell(
                  onTap: _contactSupport,

                  child: Text(
                    'puurfectlywired@gmail.com',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                _guideText(
                  'When requesting assistance, include '
                  'a description of the issue, the current '
                  'LED status, any error messages and '
                  'the troubleshooting steps you have attempted.',
                ),
              ],
            ),

            const SizedBox(height: 15),

            // GUIDE FOOTER
            Center(
              child: Column(
                children: [

                  Text(
                    'Made for your cats’ everyday routines.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Puurfectly Wired • Camosun College',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),

      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 3,
      ),
    );
  }
}