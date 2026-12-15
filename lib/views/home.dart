
import 'package:flutter/material.dart';

//pages
import 'profiles_cat/registration/new_profile_01.dart';
import 'guide.dart';
import 'profiles_cat/general/full_cat_profile.dart';

//models
import '../models/user_data_model.dart';
import '../models/cat_profile_model.dart';

//services
import '../services/user_data_service.dart';
import '../services/cat_profile_service.dart';
import '../services/cat_registration_service.dart';

//widgets
import '../widgets/app_bar.dart';
import '../widgets/drawer.dart';
import '../widgets/bottom_nav_bar.dart';

///////////////////////////////////////////HOME PAGE//////////////////////////////////////////
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}


////////////////////////////////////////////HOME PAGE STATE//////////////////////////////////////////
class _HomePageState extends State<HomePage> {

  bool isLoading = true;

  List<CatProfile> catProfiles = [];
  UserData? userData;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  // LOAD HOME PAGE DATA FROM FIREBASE
  Future<void> _loadHomeData() async {
    try {
      final results = await Future.wait<dynamic>([
        UserDataService().getCurrentUserData(),
        ProfileService.getProfiles(),
      ]);

      if (!mounted) return;

      setState(() {
        userData = results[0] as UserData?;
        catProfiles = results[1] as List<CatProfile>;
        isLoading = false;
      });

    } catch (e) {
      debugPrint('ERROR LOADING HOME PAGE: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // REFRESH HOME PAGE DATA
  void refreshCatProfiles() {
    setState(() {
      isLoading = true;
    });

    _loadHomeData();
  }


//////////////////////////////////////////////////BUILD PAGE//////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: const MyAppBar(
       title: 'Puurfectly WIRED',
       showAppLogo: true,
       showBackButton: false,
       showHamburgerMenu: true,
      ),
      endDrawer: const MyDrawer(),
      
      
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // WELCOME SECTION
                    Container(
                      width: double.infinity,
                      height: 130,
                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [

                          // USER WELCOME MESSAGE
                          Text(
                            userData != null && userData!.firstName.trim().isNotEmpty
                                ? 'Welcome ${userData!.firstName.trim()}!'
                                : 'Welcome!',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            'A little more insight. A lot more PUURs.',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 40),

                    // DEVICES HEADING
                    Row(
                      children: [
                        Text(
                          'User Guide',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: Divider(thickness: 1),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // USER GUIDE BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 80,

                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          elevation: 0,
                        ),

                        onPressed: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              transitionDuration: Duration.zero,
                              reverseTransitionDuration: Duration.zero,
                              pageBuilder: (context, animation, secondaryAnimation) =>
                                  const GuidePage(),
                            ),
                          );
                        },

                        child: Row(
                          children: [

                            // GUIDE ICON
                            Icon(
                              Icons.menu_book,
                              size: 26,
                              color: Theme.of(context).colorScheme.primary,
                            ),

                            const SizedBox(width: 15),

                            // TITLE + SUBTITLE
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [

                                  // TITLE
                                  Text(
                                    'Explore the User Guide',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  // SUBTITLE
                                  Text(
                                    'Setup, features & troubleshooting',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // RIGHT ARROW
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // CAT PROFILES HEADING
                    const Row(
                      children: [
                        Text(
                          'Cat Profiles',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: Divider(thickness: 1),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // CAT PROFILE LIST
                    Column(
                      children: [

                        for (final cat in catProfiles) ...[

                          // CAT PROFILE CARD
                          SizedBox(
                            width: double.infinity,
                            height: 80,

                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context).colorScheme.surfaceContainer,
                                foregroundColor:
                                    Theme.of(context).colorScheme.onSurface,
                                elevation: 0,
                              ),

                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) =>
                                        FullProfilePage(cat: cat),
                                    transitionDuration: Duration.zero,
                                    reverseTransitionDuration: Duration.zero,
                                  ),
                                );

                                if (!mounted) return;

                                refreshCatProfiles();
                              },

                              child: Row(
                                children: [

                                  // CAT IMAGE
                                  ClipOval(
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,

                                      child: cat.imagePath != null &&
                                              cat.imagePath!.startsWith('https://')

                                          // IMAGE FROM FIREBASE STORAGE
                                          ? Image.network(
                                              cat.imagePath!,
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,

                                              errorBuilder: (context, error, stackTrace) {
                                                debugPrint('ERROR LOADING HOME CAT IMAGE: $error');

                                                return Icon(
                                                  Icons.pets,
                                                  size: 30,
                                                  color: Theme.of(context).colorScheme.primary,
                                                );
                                              },
                                            )

                                          // DEFAULT PLACEHOLDER
                                          : Icon(
                                              Icons.pets,
                                              size: 30,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                      ),
                                    ),

                                  const SizedBox(width: 15),

                                  // CAT NAME
                                  Expanded(
                                    child: Text(
                                      cat.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                  // RIGHT ARROW
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 18,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ],
                    ),


                    // ADD CAT PROFILE BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 80,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          elevation: 0,
                          // shape:RoundedRectangleBorder(
                          //   borderRadius: BorderRadius.circular(40),
                          // )
                        ),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            catRegistrationRoute(
                              page: const NewProfilePage01(),
                            ),
                          );

                          if (!mounted) return;

                          refreshCatProfiles();
                        },
                        icon: Icon(
                          Icons.add_circle_outline,
                          size: 30,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        label: const Text('Create a Cat Profile'),
                      ),
                    ),

                    const SizedBox(height: 40),

                  ],
                ),
              ),
            ),

      
      bottomNavigationBar: const MyBottomNavBar(
        selectedIndex: 0,
      ),
    );
  }
}