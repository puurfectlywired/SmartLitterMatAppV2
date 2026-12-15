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

  //////////////////////////////////////////TABLE OF CONTENTS//////////////////////////////////////////
  final GlobalKey _gettingStartedKey = GlobalKey();
  final GlobalKey _systemStatusKey = GlobalKey();
  final GlobalKey _usingPuurKey = GlobalKey();
  final GlobalKey _maintenanceKey = GlobalKey();
  final GlobalKey _troubleshootingKey = GlobalKey();
  final GlobalKey _importantInformationKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final sectionContext = key.currentContext;
    if (sectionContext == null) return;

    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
  }

  Widget _contentsLink(String title, GlobalKey key) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _scrollToSection(key),
      borderRadius: BorderRadius.circular(5),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded,
              size: 20, color: colors.primary),
          ],
        ),
      ),
    );
  }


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
  Widget _sectionTitle(String title, {Key? key}) {

    final colors = Theme.of(context).colorScheme;

    return Padding(
      key: key,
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
        crossAxisAlignment: CrossAxisAlignment.center,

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


            _guideCard(
              title: 'Table of Contents',
              children: [
                _contentsLink('Getting Started', _gettingStartedKey),
                _contentsLink('System Status', _systemStatusKey),
                _contentsLink('Using PUUR', _usingPuurKey),
                _contentsLink('Cleaning & Maintenance', _maintenanceKey),
                _contentsLink('Troubleshooting', _troubleshootingKey),
                _contentsLink('Important Information', _importantInformationKey),
              ],
            ),


            //////////////////////////////////////////SYSTEM SETUP//////////////////////////////////////////

            _sectionTitle('Getting Started', key: _gettingStartedKey),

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
                  'Place the mat in front of your existing litter box on a hard, dry, level floor.',
                ),

                _guideText(
                  '• Ensure all four load cell feet are evenly supported and the mat does not rock.\n'
                  '• Ensure the cover is seated.\n'
                  '• Keep camera, sensor and ventilation openings clear.\n'
                  '• Keep the litter box off the mat.\n'
                  '• Avoid carpets and rugs.',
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
                  'Open Settings, select Set up your Smart Mat, then tap Set Up Wi-Fi.',
                ),

                _guideText(
                  '1. Join PUUR-Mat-Setup in your phone’s Wi-Fi settings.\n'
                  '2. Tap Open Wi-Fi Setup in PUUR and enter your home Wi-Fi details.\n'
                  '3. Reconnect your phone to home Wi-Fi after the mat connects.\n'
                  '4. Check PUUR for a new record after your cat’s next visit.',
                ),

                _guideText(
                  'If the setup page does not open, join PUUR-Mat-Setup and visit http://10.42.0.1:8080/ in your browser.',
                ),

                _guideLink(
                  title: 'Open System Setup',
                  page: const SystemSetupPage(),
                ),

                _guideNote(
                  'The temporary hotspot appears when the mat cannot connect to a saved network and disconnects automatically once connected. Keep the mat within range of reliable home Wi-Fi.',
                ),
              ],
            ),

            // AMMONIA CALIBRATION
            _guideCard(
              title: '4. Calibrate the Ammonia Sensor',
              children: [

                _guideText(
                  'After at least four hours of continuous power, calibrate the sensor to establish a baseline.',
                ),

                _guideText(
                  '1. Start with a clean litter box in a well-ventilated area.\n'
                  '2. Open Settings and select Set up your Smart Mat.\n'
                  '3. Select Initial Calibration under Ammonia Sensor.\n'
                  '4. Tap Calibrate Ammonia Sensor, then Calibrate.\n'
                  '5. Keep the mat plugged in until calibration finishes, then check the app records.',
                ),

                _guideLink(
                  title: 'Calibrate Ammonia Sensor',
                  page: const SystemSetupPage(),
                ),

                _guideNote(
                  'PUUR estimates approximately 15 minutes for calibration. Do not rely on ammonia readings until calibration is complete.',
                ),
              ],
            ),

            // CREATE CAT PROFILES
            _guideCard(
              title: '5. Create Cat Profiles',
              children: [

                _guideText(
                  'Create a separate profile for each cat.',
                ),

                _guideText(
                  '1. Select Cats, then Create a Cat Profile.\n'
                  '2. Enter the cat’s name, sex, birthday and current weight. Add the breed if known and upload a photo when prompted.\n'
                  '3. Review the details and select Create Profile. Repeat for each cat.',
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
                  'The mat combines BLE tags, camera identification and weight verification. Assign a separate tag to each cat.',
                ),

                _guideText(
                  '1. Open Cats, select a profile and tap Unpaired to open Pair BLE Tag.\n'
                  '2. Keep the tag powered on and within Bluetooth range of the mat.\n'
                  '3. Tap Scan for Tags.\n'
                  '4. Select the correct tag and tap Pair Selected Tag. Verify its status in the profile.\n'
                  '5. Secure the tag to a properly fitted breakaway collar.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),

                _guideNote(
                  'Check tag batteries and recorded cat assignments regularly. Keep the camera clear and ensure collars do not restrict movement or cause discomfort.',
                ),
              ],
            ),


            //////////////////////////////////////////LED INDICATORS//////////////////////////////////////////

            _sectionTitle('System Status', key: _systemStatusKey),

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

            _sectionTitle('Using PUUR', key: _usingPuurKey),

            // MANAGING PROFILES
            _guideCard(
              title: 'Managing Cat Profiles',
              children: [

                _guideText(
                  'Open Cats and select a profile. Tap Edit Profile, update the information and save your changes.',
                ),

                _guideText(
                  'To remove a profile, select Delete Profile and tap Delete to confirm or Cancel to return.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),

                _guideNote(
                  'Deleting a profile removes its information, photo and associated historical records. Verify the selected cat before confirming.',
                ),
              ],
            ),

            _guideCard(
              title: 'Unpairing or Replacing a BLE Tag',
              children: [

                _guideText(
                  '1. Open Cats and select the cat profile.\n'
                  '2. Tap Paired or Connected to open Pair BLE Tag.\n'
                  '3. Select Unpair Tag.\n'
                  '4. Follow the pairing procedure to assign a replacement.',
                ),
              ],
            ),

            // CAT IDENTITY
            _guideCard(
              title: 'Confirming Cat Identity',
              children: [

                _guideText(
                  'PUUR may request manual confirmation when identification is uncertain.',
                ),

                _guideText(
                  '1. Open Alerts and select Confirm Cat.\n'
                  '2. Review the suggested cat, image and available identification information.\n'
                  '3. Select the correct cat profile if the information is accurate.\n'
                  '4. Tap Confirm. If the reading does not match any cat or the weight is inaccurate, select Delete Reading instead.',
                ),

                _guideText(
                  'Confirmation adds the recorded weight and visit to the selected profile.',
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
                  'The mat detects contact and estimates weight. When an event meets the visit criteria, the Raspberry Pi sends the processed record through Firebase to PUUR.',
                ),

                _guideText(
                  'Open a cat profile from Home or Cats to review recent activity, Weight Trend and Litter Box Visits. Compare records over time.',
                ),

                _guideText(
                  'Select a graph’s date range to review activity. For Today, swipe horizontally or pinch to zoom in and out to examine closely spaced readings.',
                ),

                _guideLink(
                  title: 'View Cat Profiles',
                  page: const ProfilesPage(),
                ),

                _guideNote(
                  'For consistent weight readings, allow your cat to stand fully on the mat. Keep the mat level and clear of furniture and the litter box. Movement and position may affect readings; review trends over time.',
                ),
              ],
            ),

            // HEALTH ALERTS
            _guideCard(
              title: 'Responding to Health Alerts',
              children: [

                _guideText(
                  'PUUR displays weight and visit frequency alerts when changes in recorded activity are detected. Check Alerts regularly.',
                ),

                _guideText(
                  '1. Open Alerts and locate the relevant cat.\n'
                  '2. Select the weight or frequency alert and review its information.\n'
                  '3. Select Acknowledge in the confirmation dialog.',
                ),

                _guideText(
                  'To review acknowledged alerts, open the top-right menu and select Health Alerts under History.',
                ),

                _guideLink(
                  title: 'View Active Alerts',
                  page: const AlertsPage(),
                ),

                _guideNote(
                  'Acknowledging an alert does not resolve a medical condition. Contact a veterinarian if you notice concerning changes in health or behaviour.',
                ),
              ],
            ),

            // HEALTH REPORTS
            _guideCard(
              title: 'Generating Health Reports',
              children: [

                _guideText(
                  'Health reports summarize recorded weight, litter box activity and health alerts over a selected period.',
                ),

                _guideText(
                  '1. Open a cat profile and tap Generate Report.\n'
                  '2. Choose a date range.\n'
                  '3. Tap Save Report to keep it in PUUR or tap the PDF icon to export it.\n'
                  '4. Open the top-right menu and select Previous Reports under History. Select your cat and open a saved report.',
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
                  'Open Settings to personalize PUUR or manage the mat.',
                ),

                _guideText(
                  '• App Theme: Light, Dark or System.\n'
                  '• Weight Units: Pounds, Kilograms or Grams.\n'
                  '• System Setup: Wi-Fi and ammonia calibration.\n'
                  '• Account Overview: Account information and password.\n'
                  '• Power: Shut Down Litter Mat.',
                ),

                _guideLink(
                  title: 'Open Settings',
                  page: const SettingsPage(),
                ),
              ],
            ),


            _guideCard(
              title: 'Managing Your PUUR Account',
              children: [

                _guideText(
                  'Open Settings and select Account Overview.',
                ),

                _guideText(
                  '• Edit Account Information: Update your details and select Save Changes.\n'
                  '• Reset Password: Follow the Change Password screen.\n'
                  '• Log Out: Sign out of PUUR.',
                ),

                _guideNote(
                  'Contact the team for assistance with account access or deletion.',
                ),
              ],
            ),

            //////////////////////////////////////////CLEANING AND MAINTENANCE//////////////////////////////////////////

            _sectionTitle('Cleaning & Maintenance', key: _maintenanceKey),

            // CLEANING ALERTS
            _guideCard(
              title: 'Responding to Cleaning Alerts',
              children: [

                _guideText(
                  'The mat monitors ammonia near the litter box and can display a Time to freshen up! alert when the configured threshold is reached.',
                ),

                _guideText(
                  '1. Open Alerts and locate the alert. Clean the litter box without spraying the enclosure.\n'
                  '2. Tap the alert and select Yes, Cleaned in the Litter Box Cleaned? dialog.\n'
                  '3. Open the top-right menu and select Cleaning Alerts under History to review previous alerts.',
                ),

                _guideLink(
                  title: 'View Cleaning Alerts',
                  page: const AlertsPage(),
                ),

                _guideNote(
                  'Confirmation requests a new baseline calibration (approximately 15 minutes). Wait until it finishes before relying on readings. Airflow, cleaning products and sensor stabilization may affect readings. Continue regular litter box cleaning even without alerts.',
                ),
              ],
            ),

            // CLEANING THE MAT
            _guideCard(
              title: 'Cleaning Your Smart Mat',
              children: [

                _guideText(
                  '1. Shut down through PUUR and unplug after shutdown completes.\n'
                  '2. Lift the removable TPU honeycomb top away from the enclosure.\n'
                  '3. Empty trapped litter into a suitable waste container.\n'
                  '4. Wipe the top with a damp cloth.\n'
                  '5. Dry completely and reseat the top.\n'
                  '6. Reconnect power with the weighing surface empty.',
                ),

                _guideText(
                  'Use a dry brush and dry cloth to clean the rigid enclosure.',
                ),

                _guideNote(
                  'Never clean while powered, immerse or spray the enclosure. Keep liquids away from openings. Avoid harsh chemicals, abrasives and excess moisture; do not force the cover.',
                ),
              ],
            ),

            // MAINTENANCE
            _guideCard(
              title: 'Routine Maintenance',
              children: [

                _guideText(
                  'Daily: Remove litter and inspect the area.',
                ),

                _guideText(
                  'Weekly: Clean the TPU surface and inspect camera and ventilation openings.',
                ),

                _guideText(
                  'Monthly: Inspect the cable, enclosure, load cell feet and BLE tags.',
                ),

                _guideText(
                  'As needed: Replace tag batteries according to manufacturer instructions and remove dust or debris.',
                ),

                _guideNote(
                  'Adjust cleaning frequency according to the number of cats and accumulated litter.',
                ),
              ],
            ),

            // SHUTDOWN
            _guideCard(
              title: 'Safely Shutting Down',
              children: [

                _guideText(
                  '1. Open Settings and scroll to Power.\n'
                  '2. Select Shut Down Litter Mat, then tap Shut Down.\n'
                  '3. Wait about three minutes after PUUR indicates shutdown is underway.\n'
                  '4. Confirm the mat has powered off before unplugging the USB-C adapter.',
                ),

                _guideLink(
                  title: 'Open Power Settings',
                  page: const SettingsPage(),
                ),

                _guideNote(
                  'Unexpected power loss may interrupt processing or damage stored files. If an electrical hazard occurs, disconnect power immediately if safe; do not wait for normal shutdown.',
                ),
              ],
            ),

            // RESTARTING
            _guideCard(
              title: 'Restarting Your Smart Mat',
              children: [

                _guideText(
                  'Clear the surface and reconnect the USB-C adapter. Keep the surface empty during startup and Wi-Fi reconnection. Check PUUR for a new record after your cat’s next visit.',
                ),
              ],
            ),


            //////////////////////////////////////////TROUBLESHOOTING//////////////////////////////////////////

            _sectionTitle('Troubleshooting', key: _troubleshootingKey),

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


            _guideCard(
              title: 'Other Troubleshooting Issues',
              children: [

                _guideText(
                  'Mat does not start: Check the approved adapter, cable and outlet.\n'
                  'No new visits: Check power, connectivity and mat placement.\n'
                  'Outdated records or missing alerts: Check internet connectivity, reopen PUUR and review Alerts.\n'
                  'BLE tag missing: Check its battery, move it closer and scan again.\n'
                  'Mat rocks: Reposition on a hard, level floor and check all four feet.\n'
                  'Persistent fault or incomplete shutdown: Check connectivity and contact the team. Avoid repeatedly disconnecting power.',
                ),

                _guideNote(
                  'If liquid enters the enclosure, disconnect power if safe and do not reconnect until inspected by a qualified person. If unusually hot, stop use, disconnect safely and contact the team. Do not repair internal electronics yourself.',
                ),
              ],
            ),

            //////////////////////////////////////////IMPORTANT INFORMATION//////////////////////////////////////////

            _sectionTitle('Important Information', key: _importantInformationKey),

            _guideCard(
              title: 'Safety Information',
              children: [

                _guideText(
                  '• Use only the supplied or recommended 5.1 V, 3 A USB-C adapter.\n'
                  '• Keep indoors and dry; inspect cables regularly.\n'
                  '• Keep ventilation and sensor openings clear.\n'
                  '• Do not stand, sit or place heavy objects on the mat. Avoid impacts.\n'
                  '• Keep cables away from walking paths and pets.\n'
                  '• Use breakaway collars and inspect tags regularly.\n'
                  '• Keep batteries and small components away from pets and children.\n'
                  '• Allow cats to become familiar with the mat without forcing them.\n'
                  '• Do not open or modify internal electronics.',
                ),

                _guideNote(
                  'Stop use if you notice sharp edges, exposed wiring, damage, unusual heat, smoke or a burning smell. Disconnect power if safe.',
                ),
              ],
            ),

            _guideCard(
              title: 'Health Monitoring Disclaimer',
              children: [

                _guideText(
                  'The mat provides supplementary weight, visit and ammonia information. Movement, environmental conditions, sensor limitations, identification errors and connectivity may affect accuracy.',
                ),

                _guideText(
                  'The system does not diagnose conditions, replace veterinary care, guarantee detection or identification of every visit, verify safe air or replace professional air-quality monitoring, regular cleaning or direct observation.',
                ),

                _guideNote(
                  'Contact a veterinarian if concerning symptoms occur. Do not delay care while waiting for an alert or additional records.',
                ),
              ],
            ),

            _guideCard(
              title: 'Privacy & Data',
              children: [

                _guideText(
                  'Camera identification and BLE tags associate activity with cat profiles. Sensor records are transferred through Google Firebase to PUUR. Identification images may be retrieved from Firebase Storage for confirmation.',
                ),

                _guideText(
                  'Use a strong password and keep login details secure. Position the camera to avoid capturing private household areas.',
                ),
              ],
            ),

            _guideCard(
              title: 'Disposal',
              children: [

                _guideText(
                  'Take the mat to an appropriate electronics recycling facility rather than household waste. Recycle used BLE batteries at a designated collection facility. Keep loose batteries away from pets and children.',
                ),
              ],
            ),

            _guideCard(
              title: 'Technical Specifications',
              children: [

                _guideText(
                  '• Controller: Raspberry Pi 4.\n'
                  '• Weight sensing: Four 5 kg half-bridge load cells and HX711.\n'
                  '• Ammonia: MQ-137 and ADS1115 16-bit ADC.\n'
                  '• Identification: Raspberry Pi camera, BLE tags and weight verification.\n'
                  '• RGB status LED, intake and exhaust fans, custom PCB.\n'
                  '• Footprint: Approximately 12 × 12 in (305 × 305 mm).\n'
                  '• Removable TPU top and 3D-printed enclosure.\n'
                  '• Power: 5.1 V, 3 A USB-C.\n'
                  '• Wi-Fi required for cloud data transfer.',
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
                  'a description of the issue, approximate date and time, '
                  'LED colour or pattern, error messages, screenshots or '
                  'photos where applicable, and troubleshooting steps attempted.',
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
      ),
    );
  }
}