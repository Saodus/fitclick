import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:fitclick/views/home_view.dart';
import 'package:fitclick/views/workouts_view.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/user_page.dart';
import 'package:fitclick/main.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// This is the main page of the app that contains the bottom navigation bar and the main content.
/// It uses the [PersistentTabController] to manage the state of the bottom navigation bar.
/// The page is responsible for loading the user data and displaying the appropriate view based on the authentication status.
/// It also handles the sign-out process and navigation to the login page if the user is not authenticated.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// The state class for [HomePage].
class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final PersistentTabController _controller = PersistentTabController(initialIndex: 0);
  final AuthController _authController = AuthController(supabase: supabase);
  UserModel? currentUser;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (!mounted) return;
    
    setState(() {
      isLoading = true;
    });
    
    try {
      currentUser = await _authController.getCurrentUser();
      if (!mounted) return;
      
      if (currentUser == null) {
        _handleSignOut();
        return;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errorLoadingUserData)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _handleSignOut() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }

  List<Widget> _buildScreens(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return [
      WorkoutsView(authController: _authController, type: loc.workouts),
      WorkoutsView(authController: _authController, type: loc.stats),
      const UserPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (currentUser == null) {
      return LoginPage();
    }

    final screens = _buildScreens(context);
    
    return WillPopScope(
      onWillPop: () async {
        if (_controller.index != 0) {
          _controller.jumpToTab(0);
          return false;
        }
        return true;
      },
      child: HomeView(
        currentUser: currentUser,
        controller: _controller,
        screens: screens,
        onProfilePressed: () => _controller.jumpToTab(2),
        onExercisePressed: () => _controller.jumpToTab(1),
      ),
    );
  }
}