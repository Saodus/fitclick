import 'package:flutter/material.dart';
import '../../main.dart';

class UserPage extends StatelessWidget {

  UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('User')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('User email: ${supabase.auth.currentUser!.email}'),
            ElevatedButton(
              onPressed: () async {
                await supabase.auth.signOut();
              },
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}