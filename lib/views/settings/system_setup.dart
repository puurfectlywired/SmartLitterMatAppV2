import 'package:flutter/material.dart';

//pages
import 'wifi_settings.dart';

//services
import '../../services/ammonia_service.dart';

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

  bool isCalibrating = false;


  //////////////////////////////////////////NAVIGATE TO WI-FI SETUP//////////////////////////////////////////
  void _openWifiSetup() {

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            const WifiSettingsPage(),

        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }


  //////////////////////////////////////////REQUEST AMMONIA CALIBRATION//////////////////////////////////////////
  Future<void> _requestAmmoniaCalibration() async {

    // PREVENT MULTIPLE SIMULTANEOUS REQUESTS
    if (isCalibrating) return;

    setState(() {
      isCalibrating = true;
    });

    try {

      // SEND CALIBRATION COMMAND TO FIREBASE
      await AmmoniaService.requestAmmoniaCalibration();

      if (!mounted) return;

      // CONFIRM REQUEST WAS SENT
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ammonia calibration requested. '
            'The cycle will take approximately 5 minutes.',
          ),
        ),
      );

    } catch (e) {

      debugPrint('AMMONIA CALIBRATION ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Calibration error: $e'),
          duration: const Duration(seconds: 8),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isCalibrating = false;
        });
      }
    }
  }


  //////////////////////////////////////////CONFIRM AMMONIA CALIBRATION//////////////////////////////////////////
  Future<void> _confirmAmmoniaCalibration() async {

    if (isCalibrating) return;

    final colors = Theme.of(context).colorScheme;

    final bool? confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(

        backgroundColor: colors.surfaceContainerHigh,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        title: const Text(
          'Calibrate Ammonia Sensor?',
          textAlign: TextAlign.center,
        ),

        content: const Text(
          'Ensure that your litter box is clean and '
          'your Smart Mat is powered on before continuing.\n\n'
          'Confirming will request an ammonia baseline '
          'calibration, which takes approximately 15 minutes.',
          textAlign: TextAlign.center,
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          // CANCEL
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          // CONFIRM CALIBRATION
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),

            child: const Text('Calibrate'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // SEND CALIBRATION REQUEST
    await _requestAmmoniaCalibration();
  }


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
      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            //////////////////////////////////////////WI-FI SETUP//////////////////////////////////////////
            _sectionHeading('Wi-Fi'),

            const SizedBox(height: 20),

            _buildWifiSetupCard(),

            const SizedBox(height: 40),


            //////////////////////////////////////////AMMONIA SENSOR//////////////////////////////////////////
            _sectionHeading('Ammonia Sensor'),

            const SizedBox(height: 20),

            _buildAmmoniaCalibrationCard(),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }


  //////////////////////////////////////////WI-FI SETUP CARD//////////////////////////////////////////
  Widget _buildWifiSetupCard() {

    final colors = Theme.of(context).colorScheme;

    return Container(

      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // WI-FI SETUP INFORMATION
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [

              // WI-FI ICON
              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons.wifi_rounded,
                  size: 30,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 15),

              // WI-FI TITLE AND DESCRIPTION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(
                      'Wi-Fi Setup',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Connect your Smart Mat to '
                      'your home Wi-Fi network.',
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

          const SizedBox(height: 20),

          // WI-FI SETUP BUTTON
          SizedBox(
            width: double.infinity,

            child: ElevatedButton(

              onPressed: _openWifiSetup,

              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,

                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),

              child: const Text(
                'Set Up Wi-Fi',
              ),
            ),
          ),
        ],
      ),
    );
  }


  //////////////////////////////////////////AMMONIA CALIBRATION CARD//////////////////////////////////////////
  Widget _buildAmmoniaCalibrationCard() {

    final colors = Theme.of(context).colorScheme;

    return Container(

      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // CALIBRATION INFORMATION
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [

              // CALIBRATION ICON
              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons.tune,
                  size: 30,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 15),

              // CALIBRATION TITLE AND DESCRIPTION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(
                      'Initial Calibration',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Establish a baseline ammonia '
                      'reading for your litter box.',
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

          const SizedBox(height: 20),

          // CALIBRATION BUTTON
          SizedBox(
            width: double.infinity,

            child: ElevatedButton(

              onPressed: isCalibrating
                  ? null
                  : _confirmAmmoniaCalibration,

              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,

                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),

              child: Text(
                isCalibrating
                    ? 'Sending Request...'
                    : 'Calibrate Ammonia Sensor',
              ),
            ),
          ),
        ],
      ),
    );
  }


  //////////////////////////////////////////SECTION HEADING//////////////////////////////////////////
  Widget _sectionHeading(String title) {

    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),

        const SizedBox(width: 15),

        Expanded(
          child: Divider(
            color: colors.outlineVariant,
          ),
        ),
      ],
    );
  }
}