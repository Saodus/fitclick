import 'package:flutter/material.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// UserView is the view that contains the user's profile information and allows
/// the user to update their email and password. It also provides a sign-out button.
class UserView extends StatelessWidget {
  final UserModel? user;
  final bool isSigningOut;
  final VoidCallback onSignOut;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onUpdateEmail;
  final VoidCallback onUpdatePassword;


  const UserView({
    super.key,
    required this.user,
    required this.isSigningOut,
    required this.onSignOut,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onUpdateEmail,
    required this.onUpdatePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.profile),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: AppLocalizations.of(context)!.logout,
            onPressed: isSigningOut ? null : onSignOut,
          )
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (isSigningOut)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: user?.email ?? AppLocalizations.of(context)!.email,
                      hintText: user?.email ?? AppLocalizations.of(context)!.enterYourEmail,
                    ),
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            onUpdateEmail();
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(200, 45),
                          ),
                          child: Text(AppLocalizations.of(context)!.updateEmail),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            // show a dialog to change password
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: Text(AppLocalizations.of(context)!.changePassword),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(
                                        controller: passwordController,
                                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.newPassword),
                                        obscureText: true,
                                      ),
                                      TextField(
                                        controller: confirmPasswordController,
                                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.confirmPassword),
                                        obscureText: true,
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        onUpdatePassword();
                                        Navigator.of(context).pop();
                                      },
                                      child: Text(AppLocalizations.of(context)!.update),
                                    ),
                                  ],
                                );
                              },
                            );
                          }, 
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(200, 45),
                          ),
                          child: Text(AppLocalizations.of(context)!.updatePassword),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
