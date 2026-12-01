
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:io';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';


//firebase
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//pages
import 'all_cat_profiles.dart';
import 'edit_cat_profile.dart';
import '../../reports/report.dart';
import '../../ble/ble_pairing.dart';

//models
import '../../../models/cat_profile_model.dart';

//services
import '../../../services/cat_profile_service.dart';
import '../../../services/cat_image_service.dart';

//other
import '../../../other/graphs.dart';
import '../../../other/cat_age_formatter.dart';
import '../../../widgets/drawer.dart';
import '../../../widgets/bottom_nav_bar.dart';
import '../../../widgets/latest_visit.dart';

//ble tag status
enum BleTagStatus {
  unpaired,
  connected,
  disconnected,
}

///////////////////////////////////////////FULL PROFILE PAGE/////////////////////////////////////
class FullProfilePage extends StatefulWidget {

  final CatProfile cat;

  const FullProfilePage({
    super.key,
    required this.cat,
  });

  @override
  State<FullProfilePage> createState() => _FullProfilePageState();
}

class _FullProfilePageState extends State<FullProfilePage> {

  late CatProfile cat;

  @override
  void initState() {
    super.initState();
    cat = widget.cat;
  }


  //////////////////////////////////////////SELECT REPORT DATE RANGE//////////////////////////////////////////
  Future<void> _selectReportDateRange() async {

    final now = DateTime.now();
    final firstDate = DateTime(2020);
    final lastDate = DateTime(now.year, now.month, now.day);

    DateTime focusedDay = lastDate;
    DateTime? startDate;
    DateTime? endDate;

    final selectedRange = await showDialog<DateTimeRange>(
      context: context,

      builder: (dialogContext) {

        return StatefulBuilder(
          builder: (context, setDialogState) {

            final colors = Theme.of(context).colorScheme;

            return Dialog(
              backgroundColor: colors.surfaceContainerHigh,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),

              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    // CALENDAR TITLE
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      child: Text(
                        'Select Report Date Range',
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // SELECTED DATE RANGE
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      child: Text(
                        startDate == null
                            ? 'Select dates'
                            : endDate == null
                                ? '${startDate!.month}/${startDate!.day}/${startDate!.year} –'
                                : '${startDate!.month}/${startDate!.day}/${startDate!.year} – ${endDate!.month}/${endDate!.day}/${endDate!.year}',
                        style: TextStyle(
                          fontSize: 26,
                          color: colors.onSurface,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Divider(
                      height: 1,
                      color: colors.outlineVariant,
                    ),

                    // RANGE CALENDAR
                    TableCalendar(
                      firstDay: firstDate,
                      lastDay: lastDate,
                      focusedDay: focusedDay,

                      rangeStartDay: startDate,
                      rangeEndDay: endDate,
                      rangeSelectionMode:
                          RangeSelectionMode.toggledOn,

                      calendarFormat: CalendarFormat.month,

                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Month',
                      },

                      startingDayOfWeek:
                          StartingDayOfWeek.sunday,

                      // SELECT RANGE
                      onRangeSelected: (
                        start,
                        end,
                        focused,
                      ) {

                        setDialogState(() {
                          startDate = start;
                          endDate = end;
                          focusedDay = focused;
                        });
                      },

                      onPageChanged: (focused) {
                        focusedDay = focused;
                      },

                      // MONTH HEADER
                      headerStyle: HeaderStyle(
                        titleCentered: false,
                        formatButtonVisible: false,

                        titleTextStyle: TextStyle(
                          fontSize: 16,
                          color: colors.onSurfaceVariant,
                        ),

                        leftChevronIcon: Icon(
                          Icons.chevron_left,
                          color: colors.onSurfaceVariant,
                        ),

                        rightChevronIcon: Icon(
                          Icons.chevron_right,
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      // CALENDAR APPEARANCE
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,

                        defaultTextStyle: TextStyle(
                          color: colors.onSurface,
                        ),

                        weekendTextStyle: TextStyle(
                          color: colors.onSurface,
                        ),

                        disabledTextStyle: TextStyle(
                          color: colors.onSurface.withValues(
                            alpha: 0.3,
                          ),
                        ),

                        // START AND END DATE CIRCLES
                        rangeStartDecoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),

                        rangeEndDecoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),

                        rangeStartTextStyle: TextStyle(
                          color: colors.onPrimary,
                        ),

                        rangeEndTextStyle: TextStyle(
                          color: colors.onPrimary,
                        ),

                        // HIGHLIGHT DATES BETWEEN
                        withinRangeDecoration:
                            const BoxDecoration(
                          shape: BoxShape.circle,
                        ),

                        withinRangeTextStyle: TextStyle(
                          color: colors.onSurface,
                        ),

                        rangeHighlightColor:
                            colors.primary.withValues(
                          alpha: 0.20,
                        ),

                        todayDecoration: BoxDecoration(
                          border: Border.all(
                            color: colors.primary,
                          ),
                          shape: BoxShape.circle,
                        ),

                        todayTextStyle: TextStyle(
                          color: colors.onSurface,
                        ),
                      ),

                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          color: colors.onSurface,
                        ),
                        weekendStyle: TextStyle(
                          color: colors.onSurface,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // CANCEL AND GENERATE BUTTONS
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,

                        children: [

                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            child: const Text('Cancel'),
                          ),

                          const SizedBox(width: 12),

                          TextButton(
                            onPressed:
                                startDate != null && endDate != null
                                    ? () {
                                        Navigator.pop(
                                          dialogContext,
                                          DateTimeRange(
                                            start: startDate!,
                                            end: endDate!,
                                          ),
                                        );
                                      }
                                    : null,
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selectedRange == null || !mounted) {
      return;
    }

    // OPEN REPORT
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ReportPage(
          cat: cat,
          startDate: selectedRange.start,
          endDate: selectedRange.end,
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }



  //////////////////////////////////////////EDIT CAT IMAGE//////////////////////////////////////////
  Future<void> _editCatImage() async {

    // CHECK THAT CAT HAS AN IMAGE
    if (cat.imagePath == null ||
        !cat.imagePath!.startsWith('https://')) {
      return;
    }

    try {

      // DOWNLOAD EXISTING IMAGE FROM FIREBASE STORAGE
      final imageUrl = await CatImageService.getCatImageUrl(cat.id);

      final client = HttpClient();

      late final List<int> imageBytes;

      try {
        final request = await client.getUrl(Uri.parse(imageUrl));
        final response = await request.close();

        if (response.statusCode != HttpStatus.ok) {
          throw Exception('Could not download cat image.');
        }

        final bytes = <int>[];

        await for (final chunk in response) {
          bytes.addAll(chunk);
        }

        imageBytes = bytes;

      } finally {
        client.close();
      }

      // SAVE IMAGE TEMPORARILY FOR CROPPER
      final directory = await getTemporaryDirectory();

      final temporaryFile = File(
        '${directory.path}/cat_rectangle_${cat.id}.jpg',
      );

      await temporaryFile.writeAsBytes(imageBytes);

      if (!mounted) return;

      // OPEN RECTANGULAR IMAGE CROPPER
      final croppedImage = await ImageCropper().cropImage(
        sourcePath: temporaryFile.path,

        compressFormat: ImageCompressFormat.jpg,

        aspectRatio: const CropAspectRatio(
          ratioX: 3,
          ratioY: 2,
        ),

        uiSettings: [

          IOSUiSettings(
            title: 'Adjust Photo',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),

          AndroidUiSettings(
            toolbarTitle: 'Adjust Photo',
            lockAspectRatio: true,
          ),
        ],
      );

      if (croppedImage == null || !mounted) return;

      // UPLOAD CROPPED IMAGE TO FIREBASE STORAGE
      final imageUrlUpdated = await CatImageService.uploadCatImage(
        catId: cat.id,
        imagePath: croppedImage.path,
      );

      // UPDATE CAT PROFILE IN FIRESTORE
      final updatedCat = CatProfile(
        id: cat.id,
        name: cat.name,
        birthday: cat.birthday,
        breed: cat.breed,
        sex: cat.sex,
        weight: cat.weight,
        imagePath: imageUrlUpdated,
      );

      await ProfileService.updateProfile(updatedCat);

      // CLEAR PREVIOUS IMAGE CACHE
      if (cat.imagePath != null) {
        await NetworkImage(cat.imagePath!).evict();
      }

      if (!mounted) return;

      // REFRESH FULL PROFILE IMAGE
      setState(() {
        cat = updatedCat;
      });

    } catch (e) {

      debugPrint('ERROR EDITING CAT IMAGE: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update cat photo.'),
        ),
      );
    }
  }



  ////////////////////////////////////////////BUILD PAGE///////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      endDrawer: const MyDrawer(),
      

      // SCROLLABLE PAGE
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // CAT IMAGE + MENU BUTTON
            Stack(
              children: [
              // CAT IMAGE
              GestureDetector(
                onTap: _editCatImage,

                child: Container(
                  width: double.infinity,
                  height: 250,
                  color: colors.surfaceContainerHighest,

                child: cat.imagePath != null &&
                        cat.imagePath!.startsWith('https://')

                    // IMAGE FROM FIREBASE STORAGE
                    ? Image.network(
                        cat.imagePath!,
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,

                        errorBuilder: (context, error, stackTrace) {
                          debugPrint('ERROR LOADING CAT IMAGE: $error');

                          return const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 60,
                              color: Colors.red,
                            ),
                          );
                        },
                      )

                    // DEFAULT PLACEHOLDER
                    : Center(
                        child: Icon(
                          Icons.add_a_photo,
                          size: 60,
                          color: colors.primary,
                        ),
                      ),
                  ),
              ),

              // HAMBURGER MENU
              Positioned(
                top: 50,
                right: 10,
                child: Builder(
                  builder: (context) {
                    return IconButton(
                      icon: const Icon(
                        Icons.menu,
                        color: Colors.white,
                        size: 30,
                      ),
                      onPressed: () {
                        Scaffold.of(context).openEndDrawer();
                      },
                    );
                  },
                ),
              ),
            ],
          ),


          // PROFILE CONTENT
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 25,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                  const SizedBox(height: 15),

                  //CAT NAME
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 8),

                  //BREED, SEX, AGE
                  Text(
                    '${cat.breed} • ${cat.sex} • ${formatCatAge(cat.birthday)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // LAST VISIT
                  LatestVisit(
                    key: ValueKey(cat.id),
                    catId: cat.id,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 25),
                  
                  //edit and ble buttons
                  Row(
                    children: [

                      // EDIT PROFILE BUTTON
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final updatedCat = await Navigator.push<CatProfile>(
                                context,
                                PageRouteBuilder<CatProfile>(
                                  pageBuilder: (_, __, ___) =>
                                      EditProfilePage(cat: cat),
                                  transitionDuration: Duration.zero,
                                  reverseTransitionDuration: Duration.zero,
                                ),
                              );

                              // UPDATE FULL PROFILE PAGE
                              if (updatedCat != null && mounted) {
                                setState(() {
                                  cat = updatedCat;
                                });
                              }
                            },
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text(
                              'Edit Profile',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // BLE STATUS BUTTON - CONNECTED TO FIREBASE
                      Expanded(
                        child: SizedBox(
                          height: 50,

                          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                            stream: FirebaseAuth.instance.currentUser == null
                                ? null
                                : FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(FirebaseAuth.instance.currentUser!.uid)
                                    .collection('cats')
                                    .doc(cat.id)
                                    .snapshots(),

                            builder: (context, snapshot) {

                              // READ BLE STATUS FROM FIREBASE
                              final data = snapshot.data?.data();

                              final String bleStatus =
                                  data?['ble_status'] as String? ?? 'unpaired';

                              // BUTTON TEXT
                              final String buttonText;

                              // BUTTON ICON
                              final IconData buttonIcon;

                              switch (bleStatus) {

                                case 'connected':
                                  buttonText = 'Connected';
                                  buttonIcon = Icons.bluetooth_connected;
                                  break;

                                case 'paired':
                                  buttonText = 'Paired';
                                  buttonIcon = Icons.bluetooth;
                                  break;

                                default:
                                  buttonText = 'Unpaired';
                                  buttonIcon = Icons.bluetooth_disabled;
                              }

                              // OPEN BLE PAIRING PAGE
                              void openBlePairingPage() {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        BlePairingPage(cat: cat),
                                    transitionDuration: Duration.zero,
                                    reverseTransitionDuration: Duration.zero,
                                  ),
                                );
                              }

                              // CONNECTED OR PAIRED BUTTON
                              if (bleStatus == 'connected' ||
                                  bleStatus == 'paired') {

                                return ElevatedButton.icon(
                                  onPressed: openBlePairingPage,

                                  icon: Icon(
                                    buttonIcon,
                                    size: 18,
                                  ),

                                  label: Text(
                                    buttonText,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                );
                              }

                              // UNPAIRED BUTTON
                              return OutlinedButton.icon(
                                onPressed: openBlePairingPage,

                                icon: Icon(
                                  buttonIcon,
                                  size: 18,
                                ),

                                label: Text(
                                  buttonText,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),


                  const SizedBox(height: 40),

                  // CURRENT STATUS TITLE
                  _sectionTitle(
                    context,
                    'Current Status',
                  ),

 
                  const SizedBox(height: 15),

                  //CURRENT STATUS CARD
                  CurrentStatusCard(cat: cat),

                  const SizedBox(height: 40),

                  //WEIGHT TREND TITLE
                  _sectionTitle(
                    context,
                    'Weight Trend',
                  ),

                  const SizedBox(height: 15),

                  
                  //WEIGHT TREND CARD
                  WeightTrendCard(cat: cat),

                  const SizedBox(height: 40),

                  //WEEKLY VISITS TITLE
                  _sectionTitle(
                    context,
                    'Litter Box Visits',
                  ),

                  const SizedBox(height: 15),

                  //WEEKLY VISITS CARD
                  WeeklyVisitsChart(
                    cat: cat,
                  ),

                  const SizedBox(height: 35),


                  //////////////////////////////////////////GENERATE REPORT BUTTON//////////////////////////////////////////
                  SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _selectReportDateRange,

                      icon: const Icon(Icons.description),

                      label: const Text('Generate Report'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  //DELETE PROFILE BUTTON
                  SizedBox(
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: () async {

                        final shouldDelete = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: const Text('Delete Profile'),
                              content: Text(
                                'Are you sure you want to delete ${cat.name}\'s profile?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext, false);
                                  },
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext, true);
                                  },
                                  child: const Text('Delete'),
                                ),
                              ],
                            );
                          },
                        );

                        if (shouldDelete != true || !context.mounted) {
                          return;
                        }

                        try {
                          //DELETE FROM FIREBASE
                          await ProfileService.deleteProfile(cat.id);

                          if (!context.mounted) return;

                          //RETURN TO ALL PROFILES
                          Navigator.pushAndRemoveUntil(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) =>
                                  const ProfilesPage(),
                              transitionDuration: Duration.zero,
                              reverseTransitionDuration: Duration.zero,
                            ),
                            (route) => route.isFirst,
                          );

                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not delete cat profile.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete Profile'),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),

      //BOTTOM NAVIGATION
      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 1,
        allowReselect: true,
      ),
    );
  }


  ///////////////////////////////////////////SECTION TITLE///////////////////////////////////////////
  Widget _sectionTitle(BuildContext context, String title) {

    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [

        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),

        const SizedBox(width: 15),

        Expanded(
          child: Divider(
            color: colors.outlineVariant,
            thickness: 1,
          ),
        ),
      ],
    );
  }
}
