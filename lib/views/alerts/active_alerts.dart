
import 'package:flutter/material.dart';
import 'dart:async';

//models
import '../../models/cat_profile_model.dart';
import '../../models/ammonia_model.dart';
import '../../models/weight_alert_model.dart';
import '../../models/frequency_alert_model.dart';
import '../../models/id_alert_model.dart';

//services 
import '../../services/cat_profile_service.dart';
import '../../services/ammonia_service.dart';
import '../../services/weight_alert_service.dart';
import '../../services/frequency_alert_service.dart';
import '../../services/id_alert_service.dart';

//widgets
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/bottom_nav_bar.dart';

//other
import '../../other/global_variables.dart';
import '../../other/date_formatter.dart';



////////////////////////////////////////////ALERTS PAGE//////////////////////////////////////////
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

////////////////////////////////////////////ALERTS PAGE STATE//////////////////////////////////////////
class _AlertsPageState extends State<AlertsPage> {

  // WEIGHT ALERT LISTENERS
  final Map<String, StreamSubscription<List<WeightAlert>>>
      _weightSubscriptions = {};

  final Map<String, List<WeightAlert>> _weightAlertsByCat = {};

  // FREQUENCY ALERT LISTENERS
  final Map<String, StreamSubscription<List<FrequencyAlert>>>
      _frequencySubscriptions = {};

  final Map<String, List<FrequencyAlert>> _frequencyAlertsByCat = {};

  // CAT ALERT LOADING
  String? weightLoadError;
  bool isLoadingCatAlerts = true;

  //ammonia alert listener
  StreamSubscription<List<AmmoniaAlert>>? _ammoniaSubscription;
  String? selectedCatId;
  List<CatProfile> catProfiles = [];
  List<AmmoniaAlert> ammoniaAlerts = [];

  bool isLoading = true;
  String? loadError;


  //////////////////////////////////////////IDENTIFICATION ALERTS//////////////////////////////////////////
  bool IdTabSelected = false;

  late final Stream<List<IdAlert>>
      _IdAlertStream;

  final Set<String> _confirmingIds = {};

  final Map<String, Future<String>>
      _IdImageUrls = {};


  @override
  void initState() {
    super.initState();

    _IdAlertStream =
        IdAlertService.watchAlerts();

    _loadData();
  }


  //////////////////////////////////////////DISPOSE//////////////////////////////////////////
  @override
  void dispose() {

    for (final subscription in _weightSubscriptions.values) {
      subscription.cancel();
    }

    for (final subscription in _frequencySubscriptions.values) {
      subscription.cancel();
    }

    _ammoniaSubscription?.cancel();

    super.dispose();
  }

  ////////////////////////////////////////////LOAD DATA//////////////////////////////////////////
  Future<void> _loadData() async {

    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {

      // LOAD CAT PROFILES
      final profiles = await ProfileService.getProfiles();

      if (!mounted) return;

      setState(() {
        catProfiles = profiles;
        isLoading = false;
      });

      // START MONITORING ALL CAT ALERTS
      _startCatAlertListeners();

      // LISTEN FOR AMMONIA ALERTS
      await _ammoniaSubscription?.cancel();

      if (!mounted) return;

      _ammoniaSubscription =
          AmmoniaService.watchAlerts().listen(

        (alerts) {

          if (!mounted) return;

          setState(() {
            ammoniaAlerts = alerts;
            loadError = null;
          });
        },

        onError: (error) {

          debugPrint('AMMONIA FIREBASE ERROR: $error');

          if (!mounted) return;

          setState(() {
            loadError = 'Unable to load ammonia alerts:\n$error';
          });
        },
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {
        loadError = 'Unable to load alerts.';
        isLoading = false;
      });
    }
  }




  //////////////////////////////////////////START CAT ALERT LISTENERS//////////////////////////////////////////
  void _startCatAlertListeners() {

    for (final cat in catProfiles) {

      final catId = cat.id;

      // WEIGHT ALERT LISTENER
      _weightSubscriptions[catId] =
          WeightAlertService.watchAlerts(catId).listen(

        (alerts) {

          if (!mounted) return;

          setState(() {
            _weightAlertsByCat[catId] = alerts;
          });
        },

        onError: (error) {

          debugPrint('WEIGHT ALERT ERROR ($catId): $error');

          if (!mounted) return;

          setState(() {
            weightLoadError = 'Unable to load weight alerts.';
          });
        },
      );

      // FREQUENCY ALERT LISTENER
      _frequencySubscriptions[catId] =
          FrequencyAlertService.watchAlerts(catId).listen(

        (alerts) {

          if (!mounted) return;

          setState(() {
            _frequencyAlertsByCat[catId] = alerts;
          });
        },

        onError: (error) {

          debugPrint('FREQUENCY ALERT ERROR ($catId): $error');

          if (!mounted) return;

          setState(() {
            weightLoadError = 'Unable to load frequency alerts.';
          });
        },
      );
    }

    setState(() {
      isLoadingCatAlerts = false;
    });

    // CHECK ALL CATS FOR NEW ALERTS
    _checkAllCatAlerts();
  }


  //////////////////////////////////////////CHECK ALL CAT ALERTS//////////////////////////////////////////
  Future<void> _checkAllCatAlerts() async {

    for (final cat in catProfiles) {

      try {

        // CHECK WEIGHT HISTORY
        await WeightAlertService.checkWeightHistory(cat.id);

        // CHECK FREQUENCY HISTORY
        await FrequencyAlertService.checkFrequencyHistory(cat.id);

      } catch (e) {

        debugPrint(
          'CAT ALERT DETECTION ERROR (${cat.id}): $e',
        );
      }
    }
  }


  //////////////////////////////////////////AMMONIA CALIBRATION//////////////////////////////////////////
  bool isCalibrating = false;

  // SEND CALIBRATION COMMAND TO FIREBASE
  Future<bool> _requestAmmoniaCalibration() async {

    if (isCalibrating) return false;

    setState(() {
      isCalibrating = true;
    });

    try {

      // REQUEST RECALIBRATION THROUGH AMMONIA SERVICE
      await AmmoniaService.requestAmmoniaCalibration();

      if (!mounted) return true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ammonia recalibration requested. '
            'The cycle will take approximately 15 minutes.',
          ),
        ),
      );

      return true;

    } catch (e) {

      debugPrint('AMMONIA CALIBRATION ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Calibration error: $e'),
            duration: const Duration(seconds: 8),
          ),
        );
      }

      return false;

    } finally {

      if (mounted) {
        setState(() {
          isCalibrating = false;
        });
      }
    }
  }





  //////////////////////////////////////////CONFIRM LITTER BOX CLEANING//////////////////////////////////////////
  Future<void> _confirmLitterBoxCleaning(AmmoniaAlert alert) async {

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
          'Litter Box Cleaned?',
          textAlign: TextAlign.center,
        ),

        content: const Text(
          'Have you cleaned the litter box?\n\n'
          'Confirming will request a new ammonia baseline '
          'calibration, which takes approximately 15 minutes.',
          textAlign: TextAlign.center,
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),

            child: const Text('Yes, Cleaned'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // SEND RECALIBRATION COMMAND
    final calibrationRequested =
        await _requestAmmoniaCalibration();

    if (!calibrationRequested) return;

    // SAVE SELECTED ALERT TO USER HISTORY
    try {

      await AmmoniaService.moveAlertToCleanHistory(alert.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Alert moved to Clean Alert History.',
          ),
        ),
      );

    } catch (e) {

      debugPrint('AMMONIA HISTORY ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Recalibration requested, but the alert '
            'could not be saved to history: $e',
          ),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }



  ////////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      // APP BAR
      appBar: const MyAppBar(
        title: 'Active Alerts',
        showBackButton: false,
      ),

      endDrawer: const MyDrawer(),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : loadError != null
              ? Center(
                  child: Text(loadError!),
                )
              : Column(
                  children: [

                    // AMMONIA AND CAT PROFILE TABS
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),

                      child: LayoutBuilder(
                        builder: (context, constraints) {

                          final int tabCount =
                              catProfiles.length + 2;

                          const double minTabWidth = 110;

                          final double tabWidth =
                              constraints.maxWidth / tabCount;

                          final double effectiveTabWidth =
                              tabWidth < minTabWidth
                                  ? minTabWidth
                                  : tabWidth;

                          return SizedBox(
                            height: 60,

                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,

                              child: Row(
                                children: [

                                  // CLEANING TAB
                                  SizedBox(
                                    width: effectiveTabWidth,
                                    child: _alertTab(
                                      title: 'Cleaning',
                                      catId: null,
                                    ),
                                  ),

                                  // IDENTIFICATION TAB
                                  SizedBox(
                                    width: effectiveTabWidth,
                                    child: _alertTab(
                                      title: 'Confirm Cat',
                                      catId: null,
                                      isId: true,
                                    ),
                                  ),

                                  // CAT PROFILE TABS
                                  ...catProfiles.map(
                                    (cat) => SizedBox(
                                      width: effectiveTabWidth,
                                      child: _alertTab(
                                        title: cat.name,
                                        catId: cat.id,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ALERT CONTENT
                    Expanded(
                      child: _buildAlertContent(),
                    ),
                  ],
                ),

      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 2,
      ),
    );
  }

  ////////////////////////////////////////////ALERT CONTENT//////////////////////////////////////////
  Widget _buildAlertContent() {

    final colors = Theme.of(context).colorScheme;

    // IDENTIFICATION ALERTS
    if (IdTabSelected) {
      return _buildIdContent();
    }

    // CAT HEALTH ALERTS - weight and frequency
    if (selectedCatId != null) {

      // ERROR LOADING ALERTS
      if (weightLoadError != null) {
        return Center(
          child: Text(weightLoadError!),
        );
      }

      // LOADING ALERTS
      if (isLoadingCatAlerts) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // COMBINE WEIGHT AND FREQUENCY ALERTS
      final List<Object> catAlerts = [
        ...(_weightAlertsByCat[selectedCatId] ?? []),
        ...(_frequencyAlertsByCat[selectedCatId] ?? []),
      ];

      // SORT BY TIMESTAMP - NEWEST FIRST
      catAlerts.sort((a, b) {

        final dateA = a is WeightAlert
            ? a.timestamp
            : (a as FrequencyAlert).timestamp;

        final dateB = b is WeightAlert
            ? b.timestamp
            : (b as FrequencyAlert).timestamp;

        return dateB.compareTo(dateA);
      });

      // NO ACTIVE CAT ALERTS
      if (catAlerts.isEmpty) {
        return _buildEmptyPage();
      }

      // DISPLAY ALL CAT ALERTS
      return ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),

        itemCount: catAlerts.length,

        separatorBuilder: (context, index) =>
            const SizedBox(height: 15),

        itemBuilder: (context, index) {

          final alert = catAlerts[index];

          if (alert is WeightAlert) {
            return _buildWeightAlertCard(alert);
          }

          if (alert is FrequencyAlert) {
            return _buildFrequencyAlertCard(alert);
          }

          return const SizedBox.shrink();
        },
      );
    }



    // AMMONIA ALERTS
    final List<AmmoniaAlert> visibleAlerts =
        selectedCatId == null ? ammoniaAlerts : [];

    if (visibleAlerts.isEmpty) {
      return _buildEmptyPage();
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 10,
      ),

      itemCount: visibleAlerts.length,

      separatorBuilder: (context, index) =>
          const SizedBox(height: 15),

      itemBuilder: (context, index) {

        final alert = visibleAlerts[index];

        return InkWell(
          onTap: isCalibrating
              ? null
              : () => _confirmLitterBoxCleaning(alert),

          borderRadius: BorderRadius.circular(25),

          child: Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(25),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ALERT INFORMATION
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    // ALERT ICON
                      Container(
                        width: 55,
                        height: 55,

                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),

                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: colors.primary,
                          size: 30,
                        ),
                      ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // ALERT TITLE
                          Text(
                            'Time to freshen up!',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // ALERT DESCRIPTION
                          Text(
                            alert.percentIncrease == null
                                ? 'Your litter box may need cleaning. '
                                  'Ammonia levels are elevated.'
                                : 'Your litter box may need cleaning. '
                                  // 'Ammonia levels have increased by '
                                  // '${alert.percentIncrease!.toStringAsFixed(1)}%.'
                                  ,

                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: colors.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ALERT TIMESTAMP
                          Text(
                            'Detected: ${formatAppDate(alert.timestamp)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Divider(
                  height: 1,
                  color: colors.outlineVariant,
                ),

                const SizedBox(height: 14),

                // CLEANING CONFIRMATION PROMPT
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Text(
                      'Tap to confirm cleaning',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.primary,
                      ),
                    ),

                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.primary,
                      size: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  //////////////////////////////////////////IDENTIFICATION ALERT CONTENT//////////////////////////////////////////
  Widget _buildIdContent() {

    return StreamBuilder<List<IdAlert>>(

      stream: _IdAlertStream,

      builder: (context, snapshot) {

        // ERROR LOADING ALERTS
        if (snapshot.hasError) {

          debugPrint(
            'IDENTIFICATION ALERT ERROR: ${snapshot.error}',
          );

          return const Center(
            child: Text(
              'Unable to load identification alerts.',
            ),
          );
        }

        // LOADING ALERTS
        if (!snapshot.hasData) {

          return const Center(
            child: CircularProgressIndicator(),
          );
        }


        final alerts = snapshot.data!;


        // NO PENDING IDENTIFICATION ALERTS
        if (alerts.isEmpty) {
          return _buildEmptyPage();
        }


        // DISPLAY IDENTIFICATION ALERTS
        return ListView.separated(

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),

          itemCount: alerts.length,

          separatorBuilder: (context, index) =>
              const SizedBox(height: 15),

          itemBuilder: (context, index) {

            return _buildIdAlertCard(
              alerts[index],
            );
          },
        );
      },
    );
  }

  //////////////////////////////////////////IDENTIFICATION ALERT CARD//////////////////////////////////////////
  Widget _buildIdAlertCard(
    IdAlert alert,
  ) {

    final colors = Theme.of(context).colorScheme;

    final isConfirming =
        _confirmingIds.contains(alert.id);

    final suggestedCat = catProfiles
        .where((cat) => cat.id == alert.catId)
        .firstOrNull;

    final bool hasSuggestion = suggestedCat != null;

    final catName = suggestedCat?.name ?? 'Unknown cat';


    return InkWell(

      onTap: isConfirming
          ? null
          : () => _confirmId(alert),

      borderRadius: BorderRadius.circular(25),

      child: Container(

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(25),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // ALERT HEADER
            Row(
              children: [

                Container(
                  width: 55,
                  height: 55,

                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    Icons.person_search_outlined,
                    color: colors.primary,
                    size: 30,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        hasSuggestion
                            ? 'Is this $catName?'
                            : 'Unable to identify cat',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Detected: '
                        '${formatAppDate(alert.timestamp)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),


            // CAPTURED IDENTIFICATION IMAGE
            _buildIdImage(alert),

            const SizedBox(height: 15),


            // RECORDED WEIGHT
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [

                Text(
                  'Recorded weight',
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                Text(
                  alert.weight == null
                      ? 'Weight unavailable'
                      : displayWeight(alert.weight!),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Divider(color: colors.outlineVariant),

            const SizedBox(height: 10),


            // IDENTIFICATION RESULTS
            Text(
              'Identification Results',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 12),

            _buildIdResult(
              title: 'Weight',
              confirmed: alert.weightConfirmed,
            ),

            const SizedBox(height: 10),

            _buildIdResult(
              title: 'Bluetooth Tag',
              confirmed: alert.bleConfirmed,
            ),

            const SizedBox(height: 10),

            _buildIdResult(
              title: 'Image Recognition',
              confirmed: alert.cameraConfirmed,
            ),

            const SizedBox(height: 18),

            Divider(
              height: 1,
              color: colors.outlineVariant,
            ),

            const SizedBox(height: 14),


            // CONFIRMATION PROMPT
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [

                Text(
                  isConfirming
                    ? 'Saving visit...'
                    : hasSuggestion
                        ? 'Tap to confirm identity'
                        : 'Tap to select cat',

                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.primary,
                  size: 22,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////IDENTIFICATION RESULT//////////////////////////////////////////
  Widget _buildIdResult({
    required String title,
    required bool confirmed,
  }) {

    final colors = Theme.of(context).colorScheme;

    final resultColor = confirmed
        ? Colors.green
        : Colors.red;

    return Row(
      children: [

        Icon(
          confirmed
              ? Icons.check_circle_outline
              : Icons.info_outline,

          color: resultColor,
          size: 20,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),

        Text(
          confirmed ? 'Matched' : 'Unconfirmed',

          style: TextStyle(
            fontSize: 13,
            color: resultColor,
          ),
        ),
      ],
    );
  }

//////////////////////////////////////////WEIGHT ALERT CARD//////////////////////////////////////////
Widget _buildWeightAlertCard(WeightAlert alert) {

  final colors = Theme.of(context).colorScheme;
  final isGain = alert.type == 'gain';

  return InkWell(
    onTap: () => _acknowledgeWeightAlert(alert),

    borderRadius: BorderRadius.circular(25),

    child: Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons.monitor_weight_outlined,
                  color: colors.primary,
                  size: 30,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      isGain
                          ? 'Weight Gain Detected'
                          : 'Weight Loss Detected',

                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${displayWeight(alert.previousWeight)}'
                      ' → '
                      '${displayWeight(alert.currentWeight)}'
                      ' (${alert.formattedPercentChange})',

                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Detected: ${formatAppDate(alert.timestamp)}',

                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Divider(
            height: 1,
            color: colors.outlineVariant,
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Text(
                'Tap to acknowledge',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                color: colors.primary,
                size: 22,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}


//////////////////////////////////////////IDENTIFICATION IMAGE//////////////////////////////////////////
Widget _buildIdImage(
  IdAlert alert,
) {

  final colors = Theme.of(context).colorScheme;

  if (alert.imagePath.isEmpty) {
    return _buildUnavailableIdImage();
  }


  // CACHE IMAGE URL REQUEST
  final imageFuture =
      _IdImageUrls.putIfAbsent(
    alert.imagePath,
    () => IdAlertService.getImageUrl(
      alert.imagePath,
    ),
  );


  return ClipRRect(

    borderRadius: BorderRadius.circular(15),

    child: FutureBuilder<String>(

      future: imageFuture,

      builder: (context, snapshot) {

        // IMAGE ERROR
        if (snapshot.hasError) {
          return _buildUnavailableIdImage();
        }


        // LOADING IMAGE
        if (!snapshot.hasData) {

          return Container(
            height: 200,
            width: double.infinity,
            color: colors.surfaceContainerHighest,

            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }


        // DISPLAY CAPTURED IMAGE
        return Image.network(

          snapshot.data!,

          width: double.infinity,
          height: 220,

          fit: BoxFit.contain,

          webHtmlElementStrategy:
              WebHtmlElementStrategy.fallback,

          errorBuilder: (context, error, stackTrace) {

            return _buildUnavailableIdImage();
          },
        );
      },
    ),
  );
}


  //////////////////////////////////////////UNAVAILABLE IDENTIFICATION IMAGE//////////////////////////////////////////
  Widget _buildUnavailableIdImage() {

    final colors = Theme.of(context).colorScheme;

    return Container(

      height: 200,
      width: double.infinity,

      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(
            Icons.broken_image_outlined,
            size: 40,
            color: colors.onSurfaceVariant,
          ),

          const SizedBox(height: 10),

          Text(
            'Identification image unavailable',
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }


  //////////////////////////////////////////CONFIRM CAT IDENTIFICATION//////////////////////////////////////////
  Future<void> _confirmId(
    IdAlert alert,
  ) async {

    if (_confirmingIds.contains(alert.id)) {
      return;
    }

    final colors = Theme.of(context).colorScheme;


    // VERIFY CAT PROFILES ARE AVAILABLE
    if (catProfiles.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Create a cat profile before confirming this visit.',
          ),
        ),
      );

      return;
    }


    // FIND SUGGESTED CAT
    final suggestedCat = catProfiles
        .where((cat) => cat.id == alert.catId)
        .firstOrNull;


    // PRESELECT SUGGESTED CAT IF AVAILABLE
    String? selectedId = suggestedCat?.id;


    // CAT SELECTION DIALOG
    final confirmedCatId = await showDialog<String>(

      context: context,

      builder: (dialogContext) {

        return StatefulBuilder(

          builder: (context, setDialogState) {

            final selectedCat = catProfiles
                .where((cat) => cat.id == selectedId)
                .firstOrNull;

            return AlertDialog(

              backgroundColor: colors.surfaceContainerHigh,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),

              title: const Text(
                'Confirm Cat Identity',
                textAlign: TextAlign.center,
              ),

              content: SizedBox(
                width: double.maxFinite,

                child: SingleChildScrollView(

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      // CONFIRMATION MESSAGE
                      Text(
                        suggestedCat != null
                            ? 'The system has identified this cat '
                              'as ${suggestedCat.name}. Please '
                              'confirm or select the correct cat.'
                            : 'The system was unable to identify '
                              'this cat. Please select the correct cat.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 14,
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // AVAILABLE CAT PROFILES
                      ...catProfiles.map((cat) {

                        final bool isSuggested =
                            cat.id == suggestedCat?.id;

                        final bool isSelected =
                            cat.id == selectedId;

                        return Padding(

                          padding: const EdgeInsets.only(
                            bottom: 10,
                          ),

                          child: InkWell(

                            borderRadius:
                                BorderRadius.circular(15),

                            onTap: () {

                              setDialogState(() {
                                selectedId = cat.id;
                              });
                            },

                            child: Container(

                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(

                                color: isSelected
                                  ? colors.primary
                                  : colors.surfaceContainerHighest,

                                borderRadius:
                                    BorderRadius.circular(15),

                                border: Border.all(
                                  color: isSelected
                                      ? colors.primary
                                      : Colors.transparent,
                                ),
                              ),

                              child: Row(

                                children: [

                                  // CAT PROFILE IMAGE
                                  ClipOval(

                                    child: cat.imagePath != null &&
                                            cat.imagePath!.isNotEmpty

                                        ? Image.network(

                                            cat.imagePath!,

                                            width: 45,
                                            height: 45,

                                            fit: BoxFit.cover,

                                            webHtmlElementStrategy:
                                                WebHtmlElementStrategy
                                                    .fallback,

                                            errorBuilder:
                                                (context, error, stackTrace) {

                                              return _buildCatPlaceholder();
                                            },
                                          )

                                        : _buildCatPlaceholder(),
                                  ),

                                  const SizedBox(width: 12),


                                  // CAT NAME
                                  Expanded(

                                    child: Column(

                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [

                                        Text(
                                          cat.name,

                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                              ? colors.onPrimary
                                              : colors.onSurface,
                                          ),
                                        ),

                                        if (isSuggested) ...[

                                          const SizedBox(height: 3),

                                          Text(
                                            'Suggested cat',

                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isSelected
                                                ? colors.onPrimary
                                                : colors.primary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  // SELECTION ICON
                                  Icon(

                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,

                                    color: isSelected
                                        ? colors.onPrimaryContainer
                                        : colors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 10),

                      Divider(color: colors.outlineVariant),

                      const SizedBox(height: 10),

                      // CONFIRMATION DESCRIPTION
                      Text(

                        selectedCat == null
                            ? 'Select a cat to continue.'
                            : 'The recorded weight and litter box '
                              'visit will be added to '
                              '${selectedCat.name}\'s profile.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 13,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),


              // DIALOG BUTTONS
              actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),

              actions: [

                Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    // CANCEL AND CONFIRM BUTTONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                      children: [

                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),

                          child: const Text('Cancel'),
                        ),

                        ElevatedButton(
                          onPressed: selectedId == null
                              ? null
                              : () => Navigator.pop(
                                    dialogContext,
                                    selectedId,
                                  ),

                          child: const Text('Confirm'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // DELETE FAULTY READING
                    TextButton.icon(

                      onPressed: () => Navigator.pop(
                        dialogContext,
                        '__delete__',
                      ),

                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                      ),

                      label: const Text('Delete Reading'),

                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );


    // USER CANCELLED CONFIRMATION
    if (!mounted || confirmedCatId == null) {
      return;
    }

    // USER REQUESTED DELETION
    if (confirmedCatId == '__delete__') {
      await _deleteIdAlert(alert);
      return;
    }

    if (_confirmingIds.contains(alert.id)) {
      return;
    }


    // GET CONFIRMED CAT NAME
    final confirmedCatName = catProfiles
        .where((cat) => cat.id == confirmedCatId)
        .map((cat) => cat.name)
        .firstOrNull ?? confirmedCatId;


    // PREVENT MULTIPLE CONFIRMATION REQUESTS
    setState(() {
      _confirmingIds.add(alert.id);
    });


    try {

      // TRANSFER DATA TO USER-SELECTED CAT
      await IdAlertService.confirmIdentification(
        logId: alert.id,
        catId: confirmedCatId,
      );

      _IdImageUrls.remove(alert.imagePath);

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Visit successfully added to '
              '$confirmedCatName\'s profile.',
            ),
          ),
        );
      }


      // CHECK HEALTH ALERTS FOR CONFIRMED CAT
      try {

        await WeightAlertService.checkWeightHistory(
          confirmedCatId,
        );

        await FrequencyAlertService.checkFrequencyHistory(
          confirmedCatId,
        );

      } catch (e) {

        debugPrint(
          'HEALTH ALERT CHECK ERROR: $e',
        );
      }


    } catch (e) {

      debugPrint('IDENTIFICATION CONFIRMATION ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to confirm identification: $e',
          ),
        ),
      );


    } finally {

      if (mounted) {

        setState(() {
          _confirmingIds.remove(alert.id);
        });
      }
    }
  }

  //////////////////////////////////////////DELETE IDENTIFICATION ALERT//////////////////////////////////////////
  Future<void> _deleteIdAlert(
    IdAlert alert,
  ) async {

    if (_confirmingIds.contains(alert.id)) {
      return;
    }

    final colors = Theme.of(context).colorScheme;

    // CONFIRM DELETION
    final confirmed = await showDialog<bool>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        backgroundColor: colors.surfaceContainerHigh,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        title: const Text(
          'Delete Reading?',
          textAlign: TextAlign.center,
        ),

        content: const Text(
          'The recorded weight and litter box visit '
          'will be permanently deleted and will not '
          'be added to any cat profile.\n\n'
          'This action cannot be undone.',
          textAlign: TextAlign.center,
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),

            child: const Text('Cancel'),
          ),

          ElevatedButton(

            onPressed: () =>
                Navigator.pop(dialogContext, true),

            style: ElevatedButton.styleFrom(
            // backgroundColor: const Color(0xFFC62828),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),

            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    if (_confirmingIds.contains(alert.id)) return;

    // PREVENT MULTIPLE REQUESTS
    setState(() {
      _confirmingIds.add(alert.id);
    });

    try {

      // DELETE FAULTY READING
      await IdAlertService.deleteId(
        logId: alert.id,
      );

      // REMOVE CACHED IMAGE URL
      _IdImageUrls.remove(alert.imagePath);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Faulty reading successfully deleted.',
          ),
        ),
      );

    } catch (e) {

      debugPrint('IDENTIFICATION DELETION ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to delete reading: $e',
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {
          _confirmingIds.remove(alert.id);
        });
      }
    }
  }

  //////////////////////////////////////////CAT IMAGE PLACEHOLDER//////////////////////////////////////////
  Widget _buildCatPlaceholder() {

    final colors = Theme.of(context).colorScheme;

    return Container(

      width: 45,
      height: 45,

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        shape: BoxShape.circle,
      ),

      child: Icon(
        Icons.pets,
        size: 24,
        color: colors.primary,
      ),
    );
  }


//////////////////////////////////////////FREQUENCY ALERT CARD//////////////////////////////////////////
Widget _buildFrequencyAlertCard(FrequencyAlert alert) {

  final colors = Theme.of(context).colorScheme;
  final isIncrease = alert.type == 'increase';

  return InkWell(
    onTap: () => _acknowledgeFrequencyAlert(alert),

    borderRadius: BorderRadius.circular(25),

    child: Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons.bar_chart_rounded,
                  color: colors.primary,
                  size: 30,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      isIncrease
                          ? 'Visit Frequency Increased'
                          : 'Visit Frequency Decreased',

                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${alert.averageVisits.toStringAsFixed(1)}'
                      ' → '
                      '${alert.currentVisits.toStringAsFixed(1)} visits/day'
                      ' (${alert.formattedPercentChange})',

                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ALERT TIMESTAMP
                    Text(
                      'Detected: ${formatAppDate(alert.timestamp)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Divider(
            height: 1,
            color: colors.outlineVariant,
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Text(
                'Tap to acknowledge',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                color: colors.primary,
                size: 22,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}



  //////////////////////////////////////////ACKNOWLEDGE WEIGHT ALERT//////////////////////////////////////////
  Future<void> _acknowledgeWeightAlert(
    WeightAlert alert,
  ) async {

    final colors = Theme.of(context).colorScheme;

    final catName = catProfiles
      .where((cat) => cat.id == alert.catId)
      .map((cat) => cat.name)
      .firstOrNull ?? 'cat';

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surfaceContainerHigh,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        title: const Text(
          'Acknowledge Weight Alert?',
          textAlign: TextAlign.center,
        ),

        content: Text(
          'This alert will be moved to $catName\'s '
          'health alert history.',
          textAlign: TextAlign.center,
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),

            child: const Text('Acknowledge'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {

      await WeightAlertService.acknowledgeAlert(
        catId: alert.catId,
        alertId: alert.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weight alert moved to history.'),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to acknowledge alert: $e'),
        ),
      );
    }
  }



  //////////////////////////////////////////ACKNOWLEDGE FREQUENCY ALERT//////////////////////////////////////////
  Future<void> _acknowledgeFrequencyAlert(
    FrequencyAlert alert,
  ) async {

    final colors = Theme.of(context).colorScheme;

    final catName = catProfiles
      .where((cat) => cat.id == alert.catId)
      .map((cat) => cat.name)
      .firstOrNull ?? 'cat';

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surfaceContainerHigh,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),

        title: const Text(
          'Acknowledge Frequency Alert?',
          textAlign: TextAlign.center,
        ),

        content: Text(
          'This alert will be moved to $catName\'s '
          'frequency alert history.',
          textAlign: TextAlign.center,
        ),

        actionsAlignment: MainAxisAlignment.spaceEvenly,

        actions: [

          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),

            child: const Text('Acknowledge'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {

      await FrequencyAlertService.acknowledgeAlert(
        catId: alert.catId,
        alertId: alert.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Frequency alert moved to history.'),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to acknowledge alert: $e'),
        ),
      );
    }
  }


  ////////////////////////////////////////////EMPTY PAGE//////////////////////////////////////////
  Widget _buildEmptyPage() {

    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          // NOTIFICATION ICON
          Container(
            width: 95,
            height: 95,

            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),

            child: Icon(
              Icons.notifications_none_rounded,
              size: 48,
              color: colors.primary,
            ),
          ),

          const SizedBox(height: 20),

          // EMPTY MESSAGE
          Text(
            'All caught up!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'No new alerts to display.',
            style: TextStyle(
              fontSize: 14,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////TOP BAR ALERT TAB//////////////////////////////////////////
  Widget _alertTab({
    required String title,
    required String? catId,
    bool isId = false,
  }) {

    final colors = Theme.of(context).colorScheme;
    final bool selected = isId
        ? IdTabSelected
        : !IdTabSelected &&
            selectedCatId == catId;

    return GestureDetector(
      onTap: () {
        setState(() {
          IdTabSelected = isId;
          selectedCatId = catId;
        });
      },

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 5,
        ),

        child: Container(
          height: double.infinity,
          alignment: Alignment.center,

          decoration: BoxDecoration(
            color: selected
                ? colors.surfaceContainerHigh
                : Colors.transparent,

            borderRadius: BorderRadius.circular(22),
          ),

          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              fontSize: 15,

              fontWeight: selected
                  ? FontWeight.w600
                  : FontWeight.normal,

              color: selected
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }



}
