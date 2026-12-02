
import 'package:flutter/material.dart';

//models
import '../../models/cat_profile_model.dart';
import '../../models/weight_alert_model.dart';
import '../../models/frequency_alert_model.dart';

//services
import '../../services/cat_profile_service.dart';
import '../../services/weight_alert_service.dart';
import '../../services/frequency_alert_service.dart';

//widgets
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';

//other
import '../../other/global_variables.dart';
import '../../other/date_formatter.dart';

//////////////////////////////////////////WEIGHT HISTORY PAGE//////////////////////////////////////////
class HealthAlertHistoryPage extends StatefulWidget {
  const HealthAlertHistoryPage({super.key});

  @override
  State<HealthAlertHistoryPage> createState() =>
      _HealthAlertHistoryPageState();
}

//////////////////////////////////////////WEIGHT HISTORY STATE//////////////////////////////////////////
class _HealthAlertHistoryPageState extends State<HealthAlertHistoryPage> {

  String? selectedCatId;

  List<CatProfile> catProfiles = [];

  bool isLoading = true;

  // HEALTH ALERT HISTORY STREAMS
  Stream<List<WeightAlert>>? _weightHistoryStream;
  Stream<List<FrequencyAlert>>? _frequencyHistoryStream;

  @override
  void initState() {
    super.initState();
    _loadCatProfiles();
  }

  //////////////////////////////////////////LOAD CAT PROFILES//////////////////////////////////////////
  Future<void> _loadCatProfiles() async {

    try {

      final profiles = await ProfileService.getProfiles();

      if (!mounted) return;

      setState(() {
        catProfiles = profiles;
        isLoading = false;
      });

      // SELECT FIRST CAT BY DEFAULT
      if (profiles.isNotEmpty) {
        _selectCat(profiles.first.id);
      }

    } catch (e) {

      debugPrint('ERROR LOADING CAT PROFILES: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////SELECT CAT//////////////////////////////////////////
  void _selectCat(String catId) {

    setState(() {

      selectedCatId = catId;

      // WATCH WEIGHT ALERT HISTORY
      _weightHistoryStream =
          WeightAlertService.watchAlertHistory(catId);

      // WATCH FREQUENCY ALERT HISTORY
      _frequencyHistoryStream =
          FrequencyAlertService.watchAlertHistory(catId);
    });
  }


  //////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: const MyAppBar(
        title: 'Health Alert History',
        showBackButton: false,
      ),

      endDrawer: const MyDrawer(),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [

                // CAT PROFILE TABS
                _buildCatTabs(),

                const SizedBox(height: 25),

                // WEIGHT HISTORY
                Expanded(
                  child: _buildHistoryContent(),
                ),
              ],
            ),
    );
  }

  //////////////////////////////////////////CAT PROFILE TABS//////////////////////////////////////////
  Widget _buildCatTabs() {

    if (catProfiles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {

          final tabCount = catProfiles.length;

          const minTabWidth = 110.0;

          final tabWidth =
              constraints.maxWidth / tabCount;

          final effectiveTabWidth =
              tabWidth < minTabWidth
                  ? minTabWidth
                  : tabWidth;

          return SizedBox(
            height: 60,

            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,

              child: Row(
                children: catProfiles.map((cat) {

                  return SizedBox(
                    width: effectiveTabWidth,

                    child: _catTab(
                      title: cat.name,
                      catId: cat.id,
                    ),
                  );

                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  //////////////////////////////////////////CAT TAB//////////////////////////////////////////
  Widget _catTab({
    required String title,
    required String catId,
  }) {

    final colors = Theme.of(context).colorScheme;

    final selected = selectedCatId == catId;

    return GestureDetector(
      onTap: () {
        if (selectedCatId != catId) {
          _selectCat(catId);
        }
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


  //////////////////////////////////////////HISTORY CONTENT//////////////////////////////////////////
  Widget _buildHistoryContent() {

    // NO CAT PROFILES
    if (catProfiles.isEmpty || selectedCatId == null) {
      return _buildEmptyPage(
        title: 'No Cat Profiles',
        message: 'Create a cat profile to view health alert history.',
      );
    }

    // WATCH WEIGHT ALERT HISTORY
    return StreamBuilder<List<WeightAlert>>(
      key: ValueKey(selectedCatId),

      stream: _weightHistoryStream,

      builder: (context, weightSnapshot) {

        // WATCH FREQUENCY ALERT HISTORY
        return StreamBuilder<List<FrequencyAlert>>(

          stream: _frequencyHistoryStream,

          builder: (context, frequencySnapshot) {

            // ERROR LOADING HISTORY
            if (weightSnapshot.hasError ||
                frequencySnapshot.hasError) {

              debugPrint(
                'ERROR LOADING HEALTH ALERT HISTORY: '
                '${weightSnapshot.error ?? frequencySnapshot.error}',
              );

              return _buildEmptyPage(
                title: 'Unable to Load History',
                message: 'Health alert history could not be loaded.',
              );
            }

            // LOADING HISTORY
            if (!weightSnapshot.hasData ||
                !frequencySnapshot.hasData) {

              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // COMBINE WEIGHT AND FREQUENCY ALERT HISTORY
            final List<Object> catAlerts = [
              ...weightSnapshot.data!,
              ...frequencySnapshot.data!,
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

            // NO PREVIOUS HEALTH ALERTS
            if (catAlerts.isEmpty) {
              return _buildEmptyPage(
                title: 'No Health Alert History',
                message: 'Acknowledged health alerts will appear here.',
              );
            }

            // DISPLAY ALL ACKNOWLEDGED HEALTH ALERTS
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

                // WEIGHT ALERT
                if (alert is WeightAlert) {

                  final isGain = alert.type == 'gain';

                  return _buildHistoryCard(
                    icon: Icons.monitor_weight_outlined,

                    title: isGain
                        ? 'Weight Gain Detected'
                        : 'Weight Loss Detected',

                    description:
                        '${displayWeight(alert.previousWeight)}'
                        ' → '
                        '${displayWeight(alert.currentWeight)}'
                        ' (${alert.formattedPercentChange})',

                    timestamp: alert.timestamp,
                    resolvedAt: alert.acknowledgedAt,
                  );
                }

                // FREQUENCY ALERT
                if (alert is FrequencyAlert) {

                  final isIncrease = alert.type == 'increase';

                  return _buildHistoryCard(
                    icon: Icons.bar_chart_rounded,

                    title: isIncrease
                        ? 'Visit Frequency Increased'
                        : 'Visit Frequency Decreased',

                    description:
                        '${alert.averageVisits.toStringAsFixed(1)}'
                        ' → '
                        '${alert.currentVisits.toStringAsFixed(1)} visits/day'
                        ' (${alert.formattedPercentChange})',

                    timestamp: alert.timestamp,
                    resolvedAt: alert.acknowledgedAt,
                  );
                }

                return const SizedBox.shrink();
              },
            );
          },
        );
      },
    );
  }


  //////////////////////////////////////////HISTORY CARD//////////////////////////////////////////
  Widget _buildHistoryCard({
    required IconData icon,
    required String title,
    required String description,
    required DateTime? timestamp,
    required DateTime? resolvedAt,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [

          // HEALTH ALERT ICON
          Container(
            width: 55,
            height: 55,

            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: colors.primary,
              size: 30,
            ),
          ),

          const SizedBox(width: 15),

          // ALERT INFORMATION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // ALERT TITLE
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                // ALERT DESCRIPTION
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                // DETECTION DATE
                Text(
                  timestamp == null
                      ? 'Detected: Date unavailable'
                      : 'Detected: ${formatAppDate(timestamp)}',

                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                // ACKNOWLEDGEMENT DATE
                if (resolvedAt != null) ...[

                  const SizedBox(height: 5),

                  Text(
                    'Acknowledged: ${formatAppDate(resolvedAt)}',

                    style: TextStyle(
                      fontSize: 12,
                      color: colors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////EMPTY HISTORY PAGE//////////////////////////////////////////
  Widget _buildEmptyPage({
    required String title,
    required String message,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            // HISTORY ICON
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

            // EMPTY HISTORY TITLE
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            // EMPTY HISTORY DESCRIPTION
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
