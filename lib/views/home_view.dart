import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/views/user_view.dart';
import 'package:fitclick/views/workouts_view.dart';
import 'package:fitclick/views/stats_view.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:fitclick/pages/login_page.dart';

class HomeView extends StatefulWidget {
  final AuthController authController;

  const HomeView({super.key, required this.authController});

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  final PersistentTabController _controller = PersistentTabController(initialIndex: 0);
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
      currentUser = await widget.authController.getCurrentUser();
      if (!mounted) return;
      
      if (currentUser == null) {
        _handleSignOut();
        return;
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading user data')),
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

  List<Widget> _screens() {
    return [
      _buildHomeScreen(),
      WorkoutsView(authController: widget.authController),
      StatsView(authController: widget.authController),
      UserView(
        authController: widget.authController, 
        user: currentUser, 
        onSignOut: _handleSignOut,
      ),
    ];
  }

  Future<void> _handleSignOut() async {
    try {
      await widget.authController.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => LoginPage()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    }
  }

  List<PersistentBottomNavBarItem> _navBarItems() {
    return [
      PersistentBottomNavBarItem(
        icon: Icon(Icons.home),
        title: "Home",
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
        icon: Icon(Icons.fitness_center),
        title: "Workouts",
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
      PersistentBottomNavBarItem(
      icon: Icon(Icons.bar_chart),
      title: "Stats",
      activeColorPrimary: Colors.blue,
      inactiveColorPrimary: Colors.grey,
      ),
      
      PersistentBottomNavBarItem(
        icon: Icon(Icons.person),
        title: "Profile",
        activeColorPrimary: Colors.blue,
        inactiveColorPrimary: Colors.grey,
      ),
    ];
  }

  Widget _buildHomeScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text('FitClick Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => _controller.jumpToTab(3),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome to FitClick!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text(
                'Your fitness journey starts here.',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => _controller.jumpToTab(1), 
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text('Select exercise', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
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

    return WillPopScope(
      onWillPop: () async {
        if (_controller.index != 0) {
          _controller.jumpToTab(0);
          return false;
        }
        return true;
      },
      child: PersistentTabView(
        context,
        controller: _controller,
        screens: _screens(),
        items: _navBarItems(),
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
      ),
    );
  }
}
