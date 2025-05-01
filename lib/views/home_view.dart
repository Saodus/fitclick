import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// HomeView is the view that contains the main navigation bar and the screens for the app.
class HomeView extends StatelessWidget {
  final UserModel? currentUser;
  final PersistentTabController controller;
  final List<Widget> screens;
  final VoidCallback onProfilePressed;
  final VoidCallback onExercisePressed;

  const HomeView({
    super.key,
    required this.currentUser,
    required this.controller,
    required this.screens,
    required this.onProfilePressed,
    required this.onExercisePressed,
  });

  List<PersistentBottomNavBarItem> _navBarItems(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return [
      PersistentBottomNavBarItem(
        icon: Icon(Icons.fitness_center),
        title: loc.workouts,
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.auto_graph_outlined),
        title: loc.stats,
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.person),
        title: loc.profile,
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PersistentTabView(
      context,
      controller: controller,
      screens: screens,
      items: _navBarItems(context),
      backgroundColor: Colors.white,
      hideNavigationBarWhenKeyboardAppears: true,
      navBarStyle: NavBarStyle.style3,
      handleAndroidBackButtonPress: true,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
      decoration: NavBarDecoration(
        borderRadius: BorderRadius.circular(10.0),
        colorBehindNavBar: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
    );
  }
}
