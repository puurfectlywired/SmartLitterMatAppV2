import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

//widgets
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

  // SMART MAT WI-FI SETUP INFORMATION
  static const String hotspotName = 'PUUR-Mat-Setup';

  static const String setupUrl = 'http://10.42.0.1:8080/';


  //////////////////////////////////////////OPEN WI-FI SETUP//////////////////////////////////////////
  Future<void> _openWifiSetup() async {

    try {

      final uri = Uri.parse(setupUrl);

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        throw Exception('Unable to open setup page.');
      }

    } catch (e) {

      debugPrint('WI-FI SETUP ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to open the Wi-Fi setup page. '
            'Make sure you are connected to PUUR-Mat-Setup '
            'and try again.',
          ),
        ),
      );
    }
  }


  //////////////////////////////////////////COPY HOTSPOT NAME//////////////////////////////////////////
  Future<void> _copyHotspotName() async {

    await Clipboard.setData(
      const ClipboardData(text: hotspotName),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Wi-Fi network name copied.'),
      ),
    );
  }


  //////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(

      backgroundColor: colors.surface,

      // APP BAR
      appBar: const MyAppBar(
        title: 'Wi-Fi Setup',
        showBackButton: true,
        showHamburgerMenu: true,
      ),

      // DRAWER
      endDrawer: const MyDrawer(),

      // PAGE CONTENT
      body: SingleChildScrollView(

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              //////////////////////////////////////////PAGE HEADER//////////////////////////////////////////

              Center(
                child: Container(

                  width: 90,
                  height: 90,

                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    Icons.wifi_rounded,
                    size: 45,
                    color: colors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Connect Your Smart Mat',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Connect to your home Wi-Fi network '
                'to enable health monitoring '
                'and receive updates in PUUR.',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 30),


              //////////////////////////////////////////STEP ONE//////////////////////////////////////////

              _setupCard(

                step: 1,

                title: 'Connect to your Smart Mat',

                children: [

                  _description(
                    'Open your phone\'s Wi-Fi settings '
                    'and connect to the following network:',
                  ),

                  const SizedBox(height: 15),

                  // HOTSPOT NETWORK NAME
                  Container(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: Row(

                      children: [

                        Icon(
                          Icons.wifi_rounded,
                          color: colors.primary,
                          size: 24,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            hotspotName,

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: _copyHotspotName,

                          tooltip: 'Copy network name',

                          icon: Icon(
                            Icons.copy_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Your phone may indicate that this '
                    'network has no internet connection. '
                    'This is normal during setup.',

                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),


              //////////////////////////////////////////STEP TWO//////////////////////////////////////////

              _setupCard(

                step: 2,

                title: 'Configure your home Wi-Fi',

                children: [

                  _description(
                    'Once connected to the mat\'s network, '
                    'open the setup page and enter your '
                    'home Wi-Fi information.',
                  ),

                  const SizedBox(height: 20),

                  // OPEN LOCAL SETUP WEBPAGE
                  SizedBox(

                    width: double.infinity,
                    height: 50,

                    child: ElevatedButton.icon(

                      onPressed: _openWifiSetup,

                      icon: const Icon(
                        Icons.open_in_new_rounded,
                        size: 20,
                      ),

                      label: const Text(
                        'Open Wi-Fi Setup',

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(

                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,

                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Text(
                  //   'Opens in your phone\'s browser',

                  //   textAlign: TextAlign.center,

                  //   style: TextStyle(
                  //     fontSize: 12,
                  //     color: colors.onSurfaceVariant,
                  //   ),
                  // ),
                ],
              ),

              const SizedBox(height: 20),


              //////////////////////////////////////////STEP THREE//////////////////////////////////////////

              _setupCard(

                step: 3,

                title: 'Complete setup',

                children: [

                  _description(
                    'Once your Smart Mat successfully '
                    'connects to your home Wi-Fi, its '
                    'setup hotspot will automatically '
                    'disconnect.',
                  ),

                  const SizedBox(height: 12),

                  _description(
                    'Reconnect your phone to your home '
                    'Wi-Fi and return to PUUR.',
                  ),
                ],
              ),

              const SizedBox(height: 25),


              //////////////////////////////////////////ADDITIONAL INFORMATION//////////////////////////////////////////

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                ),

                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: colors.primary,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'The setup network is available '
                        'when your Smart Mat is unable '
                        'to connect to a previously '
                        'saved Wi-Fi network.',

                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 3,
      ),
    );
  }


  //////////////////////////////////////////SETUP STEP CARD//////////////////////////////////////////
  Widget _setupCard({

    required int step,
    required String title,
    required List<Widget> children,

  }) {

    final colors = Theme.of(context).colorScheme;

    return Container(

      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [

          // STEP NUMBER AND TITLE
          Row(

            children: [

              Container(

                width: 30,
                height: 30,

                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),

                child: Center(
                  child: Text(
                    '$step',

                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ...children,
        ],
      ),
    );
  }


  //////////////////////////////////////////DESCRIPTION TEXT//////////////////////////////////////////
  Widget _description(String message) {

    final colors = Theme.of(context).colorScheme;

    return Text(
      message,

      style: TextStyle(
        fontSize: 14,
        height: 1.5,
        color: colors.onSurfaceVariant,
      ),
    );
  }

}