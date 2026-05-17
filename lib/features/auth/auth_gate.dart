import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../navigation/app_shell.dart';
import '../role/role_selection_screen.dart';
import '../profile_setup/creator_profile_setup_screen.dart';
import '../profile_setup/provider_profile_setup_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    // 🟢 If NO user session → go to role selection
    if (user == null) {
      return const RoleSelectionScreen();
    }

    // 🟡 If session exists → fetch role AND profile
    return FutureBuilder(
      future: Future.wait([
        supabase.from('users').select('role').eq('id', user.id).maybeSingle(),
        supabase.from('profiles').select().eq('id', user.id).maybeSingle(),
      ]),
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Failed to load application state.',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          );
        }

        final results = snapshot.data;
        if (results == null || results.isEmpty) {
          return const RoleSelectionScreen();
        }

        final userRec = results[0];
        final profileRec = results[1];

        if (userRec == null) {
          return const RoleSelectionScreen();
        }

        final role = userRec['role'] as String?;

        // 🔴 Check if profile is incomplete
        if (profileRec == null) {
          if (role == 'creator') {
            return const CreatorProfileSetupScreen();
          } else {
            return const ProviderProfileSetupScreen();
          }
        }

        // 🔵 Profile complete → Route to AppShell
        return AppShell(initialRole: role);
      },
    );
  }
}
