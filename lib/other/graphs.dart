
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

//models
import '../models/cat_profile_model.dart';
import '../models/weight_measurement_model.dart';
import '../models/litter_visit_model.dart';

//services
import '../services/weight_measurement_service.dart';
import '../services/litter_visit_service.dart';

//widgets
import '../widgets/latest_weight.dart';

//other
import '../other/global_variables.dart';


//////////////////////////////////////////TODAY GRAPH HELPERS//////////////////////////////////////////

// MINIMUM AND MAXIMUM VISIBLE HOURS
const double minTodaySpan = 0.25;
const double maxTodaySpan = 24.0;


// CALCULATE INITIAL VISIBLE RANGE
double getTodaySpan(List<double> timestamps) {

  if (timestamps.isEmpty) {
    return 24.0;
  }

  return (timestamps.last - timestamps.first + 1.0)
      .clamp(2.0, 24.0)
      .toDouble();
}


// CALCULATE INITIAL START POSITION
double getTodayStart(
  List<double> timestamps,
  double span,
) {

  if (timestamps.isEmpty) {
    return 0.0;
  }

  final center =
      (timestamps.first + timestamps.last) / 2;

  return (center - span / 2)
      .clamp(0.0, 24.0 - span)
      .toDouble();
}


// ADAPTIVE X AXIS INTERVAL
double getTodayInterval(double span) {

  if (span >= 18) return 6.0;
  if (span >= 12) return 3.0;
  if (span >= 6) return 2.0;
  if (span >= 3) return 1.0;
  if (span >= 1.5) return 0.5;
  if (span >= 0.75) return 0.25;
  if (span >= 0.5) return 10.0 / 60.0;

  return 5.0 / 60.0;
}


// FORMAT TIME LABEL
String formatTodayTime(double value) {

  final totalMinutes = (value * 60).round();

  final hour = (totalMinutes ~/ 60) % 24;
  final minute = totalMinutes % 60;

  final displayHour =
      hour % 12 == 0 ? 12 : hour % 12;

  final period = hour < 12 ? 'AM' : 'PM';

  if (minute == 0) {
    return '$displayHour$period';
  }

  return '$displayHour:'
      '${minute.toString().padLeft(2, '0')}'
      '$period';
}

//////////////////////////////////////////WEEKLY VISITS GRAPH//////////////////////////////////////////
class WeeklyVisitsChart extends StatefulWidget {

  final CatProfile cat;

  const WeeklyVisitsChart({
    super.key,
    required this.cat,
  });

  @override
  State<WeeklyVisitsChart> createState() =>
      _WeeklyVisitsChartState();
}


//////////////////////////////////////////WEEKLY VISITS STATE//////////////////////////////////////////
class _WeeklyVisitsChartState extends State<WeeklyVisitsChart> {

  String selectedRange = '7D';

  late Stream<List<DailyLitterVisits>> visitStream;
  late Stream<List<LitterVisit>> todayVisitStream;

  // TODAY GRAPH VIEWPORT
  double? viewportStart;
  double? viewportSpan;
  double? gestureStartSpan;
  double? gestureAnchorX;

  late DateTime startDate;
  late DateTime endDate;

  int numberOfDays = 7;


  @override
  void initState() {
    super.initState();

    _loadVisitHistory();
  }


  @override
  void didUpdateWidget(
    covariant WeeklyVisitsChart oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.cat.id != widget.cat.id) {
      _loadVisitHistory();
    }
  }


  //////////////////////////////////////////LOAD VISIT HISTORY//////////////////////////////////////////
  void _loadVisitHistory() {

    final now = DateTime.now();
    // RESET TODAY GRAPH VIEWPORT
    viewportStart = null;
    viewportSpan = null;
    gestureStartSpan = null;
    gestureAnchorX = null;

    // DETERMINE SELECTED TIME RANGE
    switch (selectedRange) {

      case 'Today':
        numberOfDays = 1;
        break;

      case '30D':
        numberOfDays = 30;
        break;

      case '90D':
        numberOfDays = 90;
        break;

      case '1Y':
        numberOfDays = 365;
        break;

      default:
        numberOfDays = 7;
    }

    // START OF FIRST DAY
    startDate = DateTime(
      now.year,
      now.month,
      now.day - (numberOfDays - 1),
    );

    // END OF TODAY
    endDate = DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).subtract(
      const Duration(microseconds: 1),
    );

    // WATCH FIREBASE VISIT DATA
    if (selectedRange == 'Today') {

      // WATCH INDIVIDUAL VISITS
      todayVisitStream =
          LitterVisitService.watchIndividualVisits(
        catId: widget.cat.id,
        startDate: startDate,
        endDate: startDate,
      );

    } else {

      // WATCH DAILY VISITS
      visitStream = LitterVisitService.watchVisitHistory(
        catId: widget.cat.id,
        startDate: startDate,
        endDate: endDate,
      );

    }
  }


  //////////////////////////////////////////CHANGE TIME RANGE//////////////////////////////////////////
  void _changeRange(String value) {

    setState(() {

      selectedRange = value;

      _loadVisitHistory();

    });
  }


  //////////////////////////////////////////FORMAT DATE LABEL//////////////////////////////////////////
  String _formatDateLabel(DateTime date) {

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    if (selectedRange == '1Y') {
      return months[date.month - 1];
    }

    return '${months[date.month - 1]} ${date.day}';
  }


  //////////////////////////////////////////GET DAY INDEX//////////////////////////////////////////
  int _getDayIndex(DateTime date) {

    final localDate = date.toLocal();

    // USE CALENDAR DATES TO AVOID DAYLIGHT SAVING ISSUES
    final firstDay = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final measurementDay = DateTime.utc(
      localDate.year,
      localDate.month,
      localDate.day,
    );

    return measurementDay.difference(firstDay).inDays;
  }


  //////////////////////////////////////////BUILD CARD//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(
        20, 22, 20, 20,
      ),

      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // TIME RANGE DROPDOWN
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [

              GraphRangeDropdown(
                value: selectedRange,
                onChanged: _changeRange,
                includeToday: true,
              ),

            ],
          ),

          const SizedBox(height: 30),

          // FIREBASE VISIT DATA
          if (selectedRange == 'Today')

            // INDIVIDUAL VISIT DATA
            StreamBuilder<List<LitterVisit>>(
              key: ValueKey(
                '${widget.cat.id}_$selectedRange',
              ),

              stream: todayVisitStream,

              builder: (context, snapshot) {

                // LOADING STATE
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const SizedBox(
                    height: 160,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // ERROR STATE
                if (snapshot.hasError) {

                  debugPrint(
                    'Error loading hourly litter visits: '
                    '${snapshot.error}',
                  );

                  return SizedBox(
                    height: 160,
                    child: Center(
                      child: Text(
                        'Unable to load visit data.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return _buildTodayVisitGraph(
                  snapshot.data ?? [],
                  colors,
                );
              },
            )

          else

            // DAILY VISIT DATA
            StreamBuilder<List<DailyLitterVisits>>(
              key: ValueKey(
                '${widget.cat.id}_$selectedRange',
              ),

              stream: visitStream,

              builder: (context, snapshot) {

                // LOADING STATE
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const SizedBox(
                    height: 160,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // ERROR STATE
                if (snapshot.hasError) {

                  debugPrint(
                    'Error loading litter visits: '
                    '${snapshot.error}',
                  );

                  return SizedBox(
                    height: 160,
                    child: Center(
                      child: Text(
                        'Unable to load visit data.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return _buildVisitGraph(
                  snapshot.data ?? [],
                  colors,
                );
              },
            ),

        ],
      ),
    );
  }

//////////////////////////////////////////BUILD TODAY VISIT GRAPH//////////////////////////////////////////
Widget _buildTodayVisitGraph(
  List<LitterVisit> visitData,
  ColorScheme colors,
) {

  // GROUP VISITS OCCURRING AT THE SAME MINUTE
  final visitCounts = <int, int>{};

  for (final visit in visitData) {

    if (!visit.visit) continue;

    final time = visit.timestamp.toLocal();

    final minute = time.hour * 60 + time.minute;

    visitCounts[minute] =
        (visitCounts[minute] ?? 0) + 1;
  }


  // GET SORTED VISIT TIMESTAMPS
  final timestamps = visitCounts.keys
      .map((minute) => minute / 60.0)
      .toList()
    ..sort();


  // DETERMINE VISIBLE GRAPH WIDTH
  final double span =
      (viewportSpan ?? getTodaySpan(timestamps))
          .clamp(minTodaySpan, maxTodaySpan)
          .toDouble();


  // DETERMINE VISIBLE GRAPH POSITION
  final double initialStart =
      getTodayStart(timestamps, span);

  final double visibleStart =
      (viewportStart ?? initialStart)
          .clamp(0.0, 24.0 - span)
          .toDouble();

  final double visibleEnd = visibleStart + span;

  final double xPadding = span / 48;

  final double xInterval = getTodayInterval(span);


  // DYNAMIC Y AXIS
  final int maxCount = visitCounts.isEmpty
      ? 0
      : visitCounts.values.reduce(
          (a, b) => a > b ? a : b,
        );

  final double maxY = maxCount < 4
      ? 4.0
      : maxCount.toDouble() + 1;

  final double yInterval = maxY <= 6
      ? 1.0
      : (maxY / 4).ceilToDouble();


  // CREATE INDIVIDUAL VISIT BARS
  final bars = <LineChartBarData>[];

  for (final entry in visitCounts.entries) {

    final x = entry.key / 60.0;

    if (x < visibleStart || x > visibleEnd) {
      continue;
    }

    bars.add(
      LineChartBarData(
        spots: [
          FlSpot(x, 0),
          FlSpot(x, entry.value.toDouble()),
        ],

        color: colors.primary,
        barWidth: 6,
        isCurved: false,
        isStrokeCapRound: true,

        dotData: const FlDotData(
          show: false,
        ),
      ),
    );
  }


  //////////////////////////////////////////INTERACTIVE GRAPH//////////////////////////////////////////
  return Column(
    children: [

      LayoutBuilder(
        builder: (context, constraints) {

          final plotWidth =
              (constraints.maxWidth - 35)
                  .clamp(1.0, double.infinity);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,

            // INITIALIZE GESTURE
            onScaleStart: (details) {

              final focalFraction =
                  ((details.localFocalPoint.dx - 35) /
                      plotWidth)
                      .clamp(0.0, 1.0)
                      .toDouble();

              gestureStartSpan = span;

              gestureAnchorX =
                  visibleStart - xPadding +
                  focalFraction *
                  (span + 2 * xPadding);
            },


            // UPDATE ZOOM AND POSITION
            onScaleUpdate: (details) {

              if (gestureStartSpan == null ||
                  gestureAnchorX == null) {
                return;
              }

              final newSpan =
                  (gestureStartSpan! / details.scale)
                      .clamp(minTodaySpan, maxTodaySpan)
                      .toDouble();

              final focalFraction =
                  ((details.localFocalPoint.dx - 35) /
                      plotWidth)
                      .clamp(0.0, 1.0)
                      .toDouble();

              final newPadding = newSpan / 48;

              final newStart = gestureAnchorX! +
                  newPadding -
                  focalFraction *
                  (newSpan + 2 * newPadding);

              setState(() {

                viewportSpan = newSpan;

                viewportStart = newStart
                    .clamp(0.0, 24.0 - newSpan)
                    .toDouble();
              });
            },


            // COMPLETE GESTURE
            onScaleEnd: (details) {

              gestureStartSpan = null;
              gestureAnchorX = null;
            },


            child: SizedBox(
              height: 160,

              child: LineChart(
                LineChartData(

                  minX: visibleStart - xPadding,
                  maxX: visibleEnd + xPadding,

                  minY: 0,
                  maxY: maxY,

                  clipData: const FlClipData.all(),

                  // GRID LINES
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yInterval,

                    getDrawingHorizontalLine: (value) {

                      return FlLine(
                        color: colors.outlineVariant,
                        strokeWidth: 1,
                      );
                    },
                  ),

                  borderData: FlBorderData(
                    show: false,
                  ),


                  // AXIS LABELS
                  titlesData: FlTitlesData(

                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),

                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: false,
                      ),
                    ),


                    // Y AXIS
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 35,
                        interval: yInterval,

                        getTitlesWidget: (value, meta) {

                          return Text(
                            value.toInt().toString(),

                            style: TextStyle(
                              fontSize: 10,
                              color: colors.onSurfaceVariant,
                            ),
                          );
                        },
                      ),
                    ),


                    // X AXIS
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        interval: xInterval,

                        getTitlesWidget: (value, meta) {

                          if (value < -0.0001 ||
                              value > 24.0001 ||
                              value < visibleStart - 0.0001 ||
                              value > visibleEnd + 0.0001) {

                            return const SizedBox.shrink();
                          }

                          if ((value / xInterval -
                              (value / xInterval)
                                  .round()).abs() > 0.001) {

                            return const SizedBox.shrink();
                          }

                          return Text(
                            formatTodayTime(value),

                            style: TextStyle(
                              fontSize: 10,
                              color: colors.onSurfaceVariant,
                            ),
                          );
                        },
                      ),
                    ),
                  ),


                  // VISIT BARS
                  lineBarsData: bars,


                  // TOUCH TOOLTIP
                  lineTouchData: LineTouchData(
                    enabled: true,

                    touchTooltipData: LineTouchTooltipData(
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,

                      getTooltipItems: (touchedSpots) {

                        return touchedSpots.map((spot) {

                          final minute =
                              (spot.x * 60).round();

                          final count =
                              visitCounts[minute] ?? 0;

                          if (spot.y == 0) {
                            return null;
                          }

                          return LineTooltipItem(
                            '${formatTodayTime(spot.x)}\n'
                            '$count '
                            '${count == 1 ? 'visit' : 'visits'}',

                            TextStyle(
                              color: colors.onSurface,
                              fontSize: 12,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),

                duration: Duration.zero,
              ),
            ),
          );
        },
      ),


      const SizedBox(height: 12),

      Center(
        child: Text(
          'Swipe to scroll • Pinch to zoom',

          style: TextStyle(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

//////////////////////////////////////////BUILD VISIT GRAPH//////////////////////////////////////////
Widget _buildVisitGraph(
  List<DailyLitterVisits> visitData,
  ColorScheme colors, {
  List<HourlyLitterVisits> hourlyData = const [],
}) {

  final isToday = selectedRange == 'Today';

  final int daysPerGroup = selectedRange == '7D'
      ? 1
      : selectedRange == '1Y'
          ? 30
          : 7;

  final int groupCount = isToday
      ? 25
      : (numberOfDays / daysPerGroup).ceil();


  // INITIALIZE GRAPH GROUPS
  final visits = List<int>.filled(
    groupCount,
    0,
  );

  final hasData = List<bool>.filled(
    groupCount,
    false,
  );


  if (isToday) {

    // ADD HOURLY VISITS TO CORRECT GROUP
    for (final visit in hourlyData) {

      if (visit.hour < 0 || visit.hour >= 24) {
        continue;
      }

      visits[visit.hour] = visit.visitCount;

      hasData[visit.hour] = visit.visitCount > 0;
    }

  } else {

    // ADD DAILY VISITS TO CORRECT GROUP
    for (final visit in visitData) {

      final dayIndex = _getDayIndex(visit.date);

      if (dayIndex < 0 ||
          dayIndex >= numberOfDays) {
        continue;
      }

      final groupIndex = dayIndex ~/ daysPerGroup;

      visits[groupIndex] += visit.visitCount;

      hasData[groupIndex] = true;
    }
  }


  // GENERATE X AXIS LABELS
  final labels = List.generate(
    groupCount,
    (index) {

      // TODAY: DISPLAY TIME OF DAY
      if (isToday) {

        final hour = index % 24;

        final displayHour =
            hour % 12 == 0 ? 12 : hour % 12;

        return '$displayHour${hour < 12 ? 'AM' : 'PM'}';
      }

      // HISTORICAL DATE LABELS
      final date = DateTime(
        startDate.year,
        startDate.month,
        startDate.day + (index * daysPerGroup),
      );

      return _formatDateLabel(date);
    },
  );


    // DYNAMIC Y AXIS
    final maxValue = visits.reduce(
      (a, b) => a > b ? a : b,
    );

    final double interval = isToday && maxValue <= 5
        ? 1.0
        : maxValue <= 10
            ? 2.0
            : (maxValue / 4).ceilToDouble();

    final double maxY = maxValue == 0
        ? (isToday ? 4.0 : 6.0)
        : ((maxValue / interval).ceil() + 1) * interval;


    //////////////////////////////////////////BAR GRAPH//////////////////////////////////////////
    return SizedBox(
      height: 160,

      child: BarChart(
        BarChartData(

          minY: 0,
          maxY: maxY,

          alignment: BarChartAlignment.spaceAround,

          // GRID LINES
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,

            getDrawingHorizontalLine: (value) {

              return FlLine(
                color: colors.outlineVariant,
                strokeWidth: 1,
              );
            },
          ),

          borderData: FlBorderData(
            show: false,
          ),

          // AXIS LABELS
          titlesData: FlTitlesData(

            topTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),

            rightTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),

            // Y AXIS
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                interval: interval,

                getTitlesWidget: (value, meta) {

                  return Text(
                    value.toInt().toString(),

                    style: TextStyle(
                      fontSize: 10,
                      color: colors.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),

            // X AXIS
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 1,

                getTitlesWidget: (value, meta) {

                  final index = value.toInt();

                  if (index < 0 ||
                      index >= labels.length ||
                      value != index.toDouble()) {

                    return const SizedBox.shrink();
                  }

                  // TODAY: DISPLAY LABELS EVERY 6 HOURS
                  if (isToday && index % 6 != 0) {

                    return const SizedBox.shrink();
                  }

                  // REDUCE LABEL CROWDING
                  if ((selectedRange == '7D' ||
                      selectedRange == '90D' ||
                      selectedRange == '1Y') &&
                      index.isOdd) {

                    return const SizedBox.shrink();
                  }

                  return Text(
                    labels[index],

                    style: TextStyle(
                      fontSize: 10,
                      color: colors.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
          ),

          // BAR DATA
          barGroups: List.generate(
            visits.length,
            (index) {

              return BarChartGroupData(
                x: index,

                barRods: [

                  BarChartRodData(

                    toY: visits[index].toDouble(),

                    width: isToday
                      ? 6
                      : selectedRange == '90D' ||
                        selectedRange == '1Y'
                          ? 10
                          : 18,

                    color: isToday && index == 24
                      ? Colors.transparent
                      : colors.primary,

                    borderRadius:
                        const BorderRadius.only(

                      topLeft: Radius.circular(5),
                      topRight: Radius.circular(5),

                    ),
                  ),

                ],

                // DO NOT SHOW TOOLTIPS FOR MISSING DATA
                showingTooltipIndicators: const [],
              );
            },
          ),

          barTouchData: BarTouchData(
            enabled: true,

            touchTooltipData: BarTouchTooltipData(

              getTooltipItem: (
                group,
                groupIndex,
                rod,
                rodIndex,
              ) {

                if (!hasData[groupIndex]) {
                  return null;
                }

                return BarTooltipItem(
                  isToday
                      ? '${labels[groupIndex]}\n'
                        '${visits[groupIndex]} '
                        '${visits[groupIndex] == 1 ? 'visit' : 'visits'}'
                      : '${visits[groupIndex]} '
                        '${visits[groupIndex] == 1 ? 'visit' : 'visits'}',

                  TextStyle(
                    color: colors.onSurface,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}




  //////////////////////////////////////////GRAPH TIME RANGE DROPDOWN//////////////////////////////////////////
  class GraphRangeDropdown extends StatelessWidget {

    final String value;
    final ValueChanged<String> onChanged;
    final bool includeToday;

    const GraphRangeDropdown({
      super.key,
      required this.value,
      required this.onChanged,
      this.includeToday = false,
    });

    @override
    Widget build(BuildContext context) {

      final colors = Theme.of(context).colorScheme;

      final ranges = {
        if (includeToday) 'Today': 'Today',
        '7D': 'Last 7 Days',
        '30D': 'Last 30 Days',
        '90D': 'Last 90 Days',
        '1Y': 'Last Year',
      };

      return DropdownButton<String>(
        value: value,
        underline: const SizedBox.shrink(),
        isDense: true,
        dropdownColor: colors.surfaceContainer,

        icon: Icon(
          Icons.keyboard_arrow_down,
          color: colors.onSurfaceVariant,
          size: 19,
        ),

        style: TextStyle(
          fontSize: 13,
          color: colors.onSurfaceVariant,
        ),

        items: ranges.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),

        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      );
    }
  }




//////////////////////////////////////////CURRENT STATUS///////////////////////////
class CurrentStatusCard extends StatefulWidget {
  final CatProfile cat;

  const CurrentStatusCard({
    super.key,
    required this.cat,
  });

  @override
  State<CurrentStatusCard> createState() =>
      _CurrentStatusCardState();
}

//////////////////////////////////////////CURRENT STATUS STATE///////////////////////////
class _CurrentStatusCardState extends State<CurrentStatusCard> {

  late Stream<List<DailyLitterVisits>> visitStream;

  //INITIALIZE STREAM
  @override
  void initState() {
    super.initState();

    _loadStatusData();
  }

  // UPDATE CAT
  @override
  void didUpdateWidget(
    covariant CurrentStatusCard oldWidget,
  ) {

    super.didUpdateWidget(oldWidget);

    if (oldWidget.cat.id != widget.cat.id) {

      _loadStatusData();
    }
  }

  //////////////////////////////////////////LOAD STATUS DATA//////////////////////////////////////////
  void _loadStatusData() {

    final now = DateTime.now();

    // START OF 7-DAY PERIOD
    final startDate = DateTime(
      now.year,
      now.month,
      now.day - 6,
    );

    // END OF TODAY
    final endDate = DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).subtract(
      const Duration(microseconds: 1),
    );

    // WATCH FIREBASE VISIT DATA
    visitStream =
        LitterVisitService.watchVisitHistory(
      catId: widget.cat.id,
      startDate: startDate,
      endDate: endDate,
    );
  }

  //////////////////////////////////////////FORMAT COUNT//////////////////////////////////////////
  String _formatCount(int? value) {

    if (value == null) return '—';

    return value.toString();
  }

  //////////////////////////////////////////FORMAT DECIMAL//////////////////////////////////////////
  String _formatDecimal(double? value) {

    if (value == null) return '—';

    return value.toStringAsFixed(0);
  }

  //////////////////////////////////////////BUILD CARD//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return StreamBuilder<List<DailyLitterVisits>>(

    stream: visitStream,

    builder: (context, snapshot) {

      // DEFAULT VALUES WHEN DATA IS UNAVAILABLE
      String visitsToday = '—';
      String dailyAverage = '—';

      // USE FIREBASE DATA WHEN AVAILABLE
      if (snapshot.hasData && !snapshot.hasError) {

        final litterVisits = snapshot.data!;

        if (litterVisits.isNotEmpty) {

          final now = DateTime.now();

          // GET TODAY'S VISIT COUNT
          final today = DateTime(
            now.year,
            now.month,
            now.day,
          );

          int todayCount = 0;

          for (final day in litterVisits) {

            final visitDate = DateTime(
              day.date.year,
              day.date.month,
              day.date.day,
            );

            if (visitDate == today) {

              todayCount = day.visitCount;

              break;
            }
          }

          visitsToday = _formatCount(todayCount);


          // CALCULATE TOTAL VISITS
          final totalVisits = litterVisits.fold<int>(
            0,
            (total, day) =>
                total + day.visitCount,
          );


          // COUNT DAYS WITH RECORDED VISITS
          final daysWithVisits = litterVisits
              .where((day) => day.visitCount > 0)
              .length;


          // CALCULATE DAILY AVERAGE
          final double? averageVisitsPerDay =
              daysWithVisits == 0
                  ? null
                  : totalVisits / daysWithVisits;

          dailyAverage = _formatDecimal(
            averageVisitsPerDay,
          );
        }
      }

      // PRINT ANY FIREBASE ERRORS
      if (snapshot.hasError) {

        debugPrint(
          'Error loading current status: '
          '${snapshot.error}',
        );
      }

        return Container(
          width: double.infinity,

          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 25,
          ),

          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(25),
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              // WEIGHT
              Expanded(
                child: Column(
                  children: [

                    LatestWeight(
                      key: ValueKey(widget.cat.id),
                      catId: widget.cat.id,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Weight',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // DIVIDER
              Container(
                height: 45,
                width: 1,
                color: colors.outlineVariant,
              ),

              // VISITS TODAY
              Expanded(
                child: Column(
                  children: [

                    Text(
                      visitsToday,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Visits Today',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // DIVIDER
              Container(
                height: 45,
                width: 1,
                color: colors.outlineVariant,
              ),

              // DAILY AVERAGE
              Expanded(
                child: Column(
                  children: [

                    Text(
                      dailyAverage,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Daily Avg.',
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
        );
      },
    );
  }
}





//////////////////////////////////////////WEIGHT TREND GRAPH//////////////////////////////////////////
class WeightTrendCard extends StatefulWidget {

  final CatProfile cat;

  const WeightTrendCard({
    super.key,
    required this.cat,
  });

  @override
  State<WeightTrendCard> createState() =>
      _WeightTrendCardState();
}

//////////////////////////////////////////WEIGHT TREND STATE//////////////////////////////////////////
class _WeightTrendCardState extends State<WeightTrendCard> {

  String selectedRange = '7D';

  late Stream<List<WeightMeasurement>> weightStream;

  late DateTime startDate;
  late DateTime endDate;

  int numberOfDays = 7;
  double? viewportStart;
  double? viewportSpan;
  double? gestureStartSpan;
  double? gestureAnchorX;

  //////////////////////////////////////////INITIALIZE GRAPH//////////////////////////////////////////
  @override
  void initState() {
    super.initState();

    _loadWeightHistory();
  }

  //////////////////////////////////////////UPDATE CAT//////////////////////////////////////////
  @override
  void didUpdateWidget(covariant WeightTrendCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.cat.id != widget.cat.id) {
      _loadWeightHistory();
    }
  }

  //////////////////////////////////////////LOAD WEIGHT HISTORY//////////////////////////////////////////
  void _loadWeightHistory() {

    final now = DateTime.now();

    // DETERMINE SELECTED TIME RANGE
    switch (selectedRange) {

      case 'Today':
        numberOfDays = 1;
        break;

      case '30D':
        numberOfDays = 30;
        break;

      case '90D':
        numberOfDays = 90;
        break;

      case '1Y':
        numberOfDays = 365;
        break;

      default:
        numberOfDays = 7;
    }

    // LOAD HISTORY INDEPENDENTLY OF THE VISIBLE WINDOW
    // RESET GRAPH VIEWPORT
    viewportStart = null;
    viewportSpan = null;
    gestureStartSpan = null;
    gestureAnchorX = null;
    startDate = selectedRange == 'Today'
        ? DateTime(now.year, now.month, now.day)
        : DateTime(2020);

    // END OF TODAY
    endDate = DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).subtract(
      const Duration(microseconds: 1),
    );

    // WATCH FIREBASE WEIGHT MEASUREMENTS
    weightStream = WeightService.watchWeightHistory(
      catId: widget.cat.id,
      startDate: startDate,
      endDate: endDate,
    );
  }

  //////////////////////////////////////////CHANGE TIME RANGE//////////////////////////////////////////
  void _changeRange(String value) {

    setState(() {

      selectedRange = value;

      _loadWeightHistory();
    });
  }

  //////////////////////////////////////////FORMAT DATE LABEL//////////////////////////////////////////
  String _formatDateLabel(DateTime date) {

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    if (selectedRange == '1Y') {
      return months[date.month - 1];
    }

    return '${months[date.month - 1]} ${date.day}';
  }

  //////////////////////////////////////////X AXIS INTERVAL//////////////////////////////////////////
  double _getXInterval() {

    switch (selectedRange) {

      case 'Today':
        return 1;

      case '30D':
        return 7;

      case '90D':
        return 21;

      case '1Y':
        return 60;

      default:
        return 2;
    }
  }

  //////////////////////////////////////////GET MEASUREMENT POSITION//////////////////////////////////////////
  double _getMeasurementX(DateTime timestamp) {

    final date = timestamp.toLocal();

    if (selectedRange == 'Today') {
      return date.hour + date.minute / 60.0 +
          date.second / 3600.0 +
          date.millisecond / 3600000.0;
    }

    // USE CALENDAR DAYS TO AVOID DAYLIGHT SAVING ISSUES
    final firstDay = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final measurementDay = DateTime.utc(
      date.year,
      date.month,
      date.day,
    );

    final days = measurementDay
        .difference(firstDay)
        .inDays;

    // INCLUDE TIME OF DAY
    final fractionOfDay =
        (date.hour * 60 + date.minute +
            date.second / 60) / 1440.0;

    return days + fractionOfDay;
  }

  //////////////////////////////////////////BUILD GRAPH CARD//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(
        20, 22, 20, 20,
      ),

      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // TIME RANGE DROPDOWN
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [

              GraphRangeDropdown(
                value: selectedRange,
                onChanged: _changeRange,
                includeToday: true,
              ),
            ],
          ),

          const SizedBox(height: 30),

          // FIREBASE WEIGHT DATA
          StreamBuilder<List<WeightMeasurement>>(
            key: ValueKey(
              '${widget.cat.id}_$selectedRange',
            ),

            stream: weightStream,

            builder: (context, snapshot) {

              // LOADING
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {

                return const SizedBox(
                  height: 160,

                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              // ERROR LOADING DATA
              if (snapshot.hasError) {

                return SizedBox(
                  height: 160,

                  child: Center(
                    child: Text(
                      'Unable to load weight data.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }

              final measurements =
                  snapshot.data ?? [];

              // NO WEIGHT MEASUREMENTS
              // if (measurements.isEmpty) {

              //   return SizedBox(
              //     height: 160,

              //     child: Center(
              //       child: Column(
              //         mainAxisAlignment:
              //             MainAxisAlignment.center,

              //         children: [

              //           Icon(
              //             Icons.monitor_weight_outlined,
              //             size: 35,
              //             color: colors.primary,
              //           ),

              //           const SizedBox(height: 10),

              //           Text(
              //             'No weight data available',
              //             style: TextStyle(
              //               fontSize: 14,
              //               color: colors.onSurfaceVariant,
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   );
              // }

              // DISPLAY WEIGHT GRAPH
              return _buildWeightGraph(
                measurements,
              );
            },
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////WEIGHT TREND GRAPH//////////////////////////////////////////
  Widget _buildWeightGraph(
    List<WeightMeasurement> measurements,
  ) {

    final colors = Theme.of(context).colorScheme;

    // CREATE GRAPH POINTS
    final List<FlSpot> spots;

    if (selectedRange != 'Today') {

      // GROUP MEASUREMENTS BY LOCAL CALENDAR DAY
      final totals = <int, double>{};
      final counts = <int, int>{};

      final firstDay = DateTime.utc(
        startDate.year,
        startDate.month,
        startDate.day,
      );

      for (final measurement in measurements) {
        final date = measurement.timestamp.toLocal();

        final day = DateTime.utc(
          date.year,
          date.month,
          date.day,
        );

        final dayIndex = day.difference(firstDay).inDays;

        if (dayIndex < 0) continue;

        totals[dayIndex] =
          (totals[dayIndex] ?? 0) +
          convertWeight(measurement.weight);

        counts[dayIndex] = (counts[dayIndex] ?? 0) + 1;
      }

      // ONE POINT PER DAY, CENTRED ON THAT CALENDAR DAY
      spots = totals.keys.map((dayIndex) {
        return FlSpot(
          dayIndex + 0.5,
          totals[dayIndex]! / counts[dayIndex]!,
        );
      }).toList()
        ..sort((a, b) => a.x.compareTo(b.x));

    } else {

      // TODAY: INDIVIDUAL MEASUREMENTS
      spots = measurements.map((measurement) {
        return FlSpot(
          _getMeasurementX(measurement.timestamp),
          convertWeight(measurement.weight),
        );
      }).toList()
        ..sort((a, b) => a.x.compareTo(b.x));
    }

    // VISIBLE WINDOW AND SCROLL LIMITS
    final isToday = selectedRange == 'Today';
    final hasMeasurements = spots.isNotEmpty;

    final today = endDate.toLocal();

    final historyEnd = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(
      DateTime.utc(
        startDate.year,
        startDate.month,
        startDate.day,
      ),
    ).inDays + 1.0;

    final double domainEnd = isToday
        ? 24.0
        : historyEnd;

    // DETERMINE VISIBLE GRAPH WIDTH
    final todayTimestamps = isToday
        ? spots.map((spot) => spot.x).toList()
        : <double>[];

    final double span = isToday
        ? (viewportSpan ?? getTodaySpan(todayTimestamps))
            .clamp(minTodaySpan, maxTodaySpan)
            .toDouble()
        : numberOfDays.toDouble();

    // DETERMINE SCROLL BOUNDARIES
    final double domainStart = isToday
        ? 0.0
        : !hasMeasurements
            ? domainEnd - span
            : (spots.first.x.floorToDouble() < domainEnd - span
                ? spots.first.x.floorToDouble()
                : domainEnd - span);

    final double latestStart = domainEnd - span;

    final double initialStart = isToday
      ? getTodayStart(todayTimestamps, span)
      : latestStart;

    final double visibleStart =
        (viewportStart ?? initialStart)
            .clamp(domainStart, latestStart)
            .toDouble();

    final double visibleEnd = visibleStart + span;
    
    // ADD HORIZONTAL SPACING TO GRAPH
    final double xPadding = selectedRange == '1Y'
        ? 15.0
        : span / 48;

    final double xInterval = isToday
      ? getTodayInterval(span)
      : selectedRange == '1Y'
          ? 1.0
          : _getXInterval();

    // DETERMINE Y AXIS BOUNDARIES
    final double minY;
    final double maxY;
    final double yInterval;

    if (spots.isEmpty) {

      // DEFAULT Y AXIS WHEN NO DATA IS AVAILABLE
      if (weightUnit == 'g') {

        minY = 3500.0;
        maxY = 5500.0;
        yInterval = 500.0;

      } else {

        minY = 8.0;
        maxY = 12.0;
        yInterval = 1.0;

      }

    } else {

    // GET MINIMUM AND MAXIMUM PLOTTED WEIGHTS
    final weightData = spots.map(
      (spot) => spot.y,
    ).toList();

    final minWeight =
        weightData.reduce((a, b) => a < b ? a : b);

    final maxWeight =
        weightData.reduce((a, b) => a > b ? a : b);

    // DYNAMIC Y AXIS
    final weightRange = maxWeight - minWeight;

    final minimumPadding =
        weightUnit == 'g' ? 100.0 : 0.2;

    final padding = weightRange * 0.15 > minimumPadding
        ? weightRange * 0.15
        : minimumPadding;

    // CALCULATE PADDED WEIGHT RANGE
    final lowerBound = (minWeight - padding)
        .clamp(0.0, double.infinity)
        .toDouble();

    final upperBound = maxWeight + padding;

    // DETERMINE IDEAL LABEL INTERVAL
    final rawInterval =
        (upperBound - lowerBound) / 4;

    // SELECT A CLEAN, READABLE INTERVAL
    final intervals = <double>[
      0.1, 0.2, 0.5,
      1, 2, 5,
      10, 20, 50,
      100, 200, 500,
      1000, 2000, 5000,
      10000, 20000, 50000,
    ];

    yInterval = intervals.firstWhere(
      (interval) => interval >= rawInterval,
      orElse: () => rawInterval.ceilToDouble(),
    );

    // ALIGN AXIS BOUNDARIES WITH INTERVALS
    minY = (lowerBound / yInterval).floor() * yInterval;

    maxY = (upperBound / yInterval).ceil() * yInterval;

  }



    final visibleSpots = spots.where((s) => s.x >= visibleStart && s.x <= visibleEnd).toList();
    final before = spots.where((s) => s.x < visibleStart);
    final after = spots.where((s) => s.x > visibleEnd);
    if (before.isNotEmpty) visibleSpots.insert(0, before.last);
    if (after.isNotEmpty) visibleSpots.add(after.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // WEIGHT UNIT
        Text(
          'Weight ($weightUnit)',
          style: TextStyle(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        // LINE GRAPH
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            // HISTORICAL RANGES: EXISTING HORIZONTAL SCROLLING
            onHorizontalDragUpdate: isToday
                ? null
                : (details) {

                    final plotWidth =
                        (constraints.maxWidth - 35)
                            .clamp(1.0, double.infinity);

                    setState(() {

                      viewportStart = (visibleStart -
                          details.delta.dx *
                          (span + 2 * xPadding) / plotWidth)
                          .clamp(domainStart, latestStart)
                          .toDouble();
                    });
                  },


            // TODAY: INITIALIZE ZOOM OR PAN GESTURE
            onScaleStart: !isToday
                ? null
                : (details) {

                    final plotWidth =
                        (constraints.maxWidth - 35)
                            .clamp(1.0, double.infinity);

                    final focalFraction =
                        ((details.localFocalPoint.dx - 35) /
                            plotWidth)
                            .clamp(0.0, 1.0)
                            .toDouble();

                    gestureStartSpan = span;

                    gestureAnchorX =
                        visibleStart - xPadding +
                        focalFraction * (span + 2 * xPadding);
                  },


            // TODAY: UPDATE ZOOM AND HORIZONTAL POSITION
            onScaleUpdate: !isToday
                ? null
                : (details) {

                    if (gestureStartSpan == null ||
                        gestureAnchorX == null) {
                      return;
                    }

                    final plotWidth =
                        (constraints.maxWidth - 35)
                            .clamp(1.0, double.infinity);

                    final newSpan =
                        (gestureStartSpan! / details.scale)
                            .clamp(minTodaySpan, maxTodaySpan)
                            .toDouble();

                    final focalFraction =
                        ((details.localFocalPoint.dx - 35) /
                            plotWidth)
                            .clamp(0.0, 1.0)
                            .toDouble();

                    final newPadding = newSpan / 48;

                    final newStart = gestureAnchorX! +
                        newPadding -
                        focalFraction * (newSpan + 2 * newPadding);

                    setState(() {

                      viewportSpan = newSpan;

                      viewportStart = newStart
                          .clamp(0.0, 24.0 - newSpan)
                          .toDouble();
                    });
                  },


            // TODAY: COMPLETE GESTURE
            onScaleEnd: !isToday
                ? null
                : (details) {

                    gestureStartSpan = null;
                    gestureAnchorX = null;
                  },
            child: SizedBox(
          height: 160,

          child: LineChart(
            LineChartData(

              minX: visibleStart - xPadding,
              maxX: visibleEnd + xPadding,
              clipData: const FlClipData.all(),

              minY: minY,
              maxY: maxY,

              // TOUCH TOOLTIP
              lineTouchData: LineTouchData(
                enabled: true,

                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,

                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {

                      return LineTooltipItem(
                        '${spot.y.toStringAsFixed(weightUnit == 'g' ? 0 : 1)} $weightUnit',

                        TextStyle(
                          color: colors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      );

                    }).toList();
                  },
                ),
              ),

              // GRID LINES
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: yInterval,

                getDrawingHorizontalLine: (value) {

                  return FlLine(
                    color: colors.outlineVariant,
                    strokeWidth: 1,
                  );
                },
              ),

              borderData: FlBorderData(
                show: false,
              ),

              // AXIS LABELS
              titlesData: FlTitlesData(

                topTitles: const AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ),

                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ),

                // Y AXIS
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    interval: yInterval,

                    minIncluded: false,
                    maxIncluded: false,

                    getTitlesWidget: (value, meta) {

                      return Text(
                        value.toStringAsFixed(
                          weightUnit == 'g' ? 0 : 1,
                        ),

                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),

                // X AXIS
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: xInterval,

                    getTitlesWidget: (value, meta) {

                      // TODAY: ADAPTIVE TIME LABELS
                      if (isToday) {

                        if (value < -0.0001 ||
                            value > 24.0001 ||
                            value < visibleStart - 0.0001 ||
                            value > visibleEnd + 0.0001) {

                          return const SizedBox.shrink();
                        }

                        if ((value / xInterval -
                            (value / xInterval).round()).abs() > 0.001) {

                          return const SizedBox.shrink();
                        }

                        return Text(
                          formatTodayTime(value),

                          style: TextStyle(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        );
                      }

                      // YEARLY VIEW: DISPLAY LABELS RELATIVE TO VISIBLE WINDOW
                      if (selectedRange == '1Y') {

                        final firstVisibleDay = visibleStart.ceil();
                        final dayIndex = value.round();
                        final relativeDay = dayIndex - firstVisibleDay;

                        // DISPLAY LABELS EVERY 60 DAYS
                        if ((value - dayIndex).abs() > 0.001 ||
                            relativeDay < 0 ||
                            relativeDay > 360 ||
                            relativeDay % 60 != 0) {

                          return const SizedBox.shrink();
                        }

                        final date = DateTime(
                          startDate.year,
                          startDate.month,
                          startDate.day + dayIndex,
                        );

                        return Text(
                          _formatDateLabel(date),
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        );
                      }

                      // ONLY DISPLAY DATES IN RANGE
                      if (value < 0 ||
                          value >= domainEnd ||
                          (value - value.round()).abs() > 0.001) {

                        return const SizedBox.shrink();
                      }

                      // CALCULATE DATE FROM X POSITION
                      final date = DateTime(
                        startDate.year,
                        startDate.month,
                        startDate.day + value.toInt(),
                      );

                      return Text(
                        _formatDateLabel(date),

                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // GRAPH LINE
              lineBarsData: [

                if (visibleSpots.isNotEmpty)
                  LineChartBarData(

                  spots: visibleSpots,

                  isCurved: true,

                  // PREVENT CURVE OVERSHOOT
                  preventCurveOverShooting: true,

                  barWidth: 3,
                  color: colors.primary,

                  // DATA POINTS
                  dotData: FlDotData(
                    show: true,

                    getDotPainter: (
                      spot,
                      percent,
                      bar,
                      index,
                    ) {

                      return FlDotCirclePainter(
                        radius: 4,
                        color: colors.primary,
                        strokeWidth: 0,
                      );
                    },
                  ),

                  // SHADED AREA
                  belowBarData: BarAreaData(
                    show: true,

                    color: colors.primary.withValues(
                      alpha: 0.12,
                    ),
                  ),
                ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
          ),
        ),

        // TODAY GRAPH INTERACTION INSTRUCTIONS
        if (isToday) ...[

          const SizedBox(height: 12),

          Center(
            child: Text(
              'Swipe to scroll • Pinch to zoom',

              style: TextStyle(
                fontSize: 11,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],

        if (!isToday && latestStart > domainStart) ...[
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}



//////////////////////////////////////////ALERT CARD////////////////////////////////
class AlertCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String time;
  final String category;
  final Color iconColor;

  const AlertCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ALERT ICON
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),

          const SizedBox(width: 12),

          // ALERT INFORMATION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    // GENERAL / PROFILE LABEL
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          fontSize: 10,
                        ),
                      ),
                    ),

                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

