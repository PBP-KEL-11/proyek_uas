import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../authentication/services/api_client.dart' as auth;
import '../authentication/services/auth_state.dart';
import '../dashboard/screens/greentrack_list.dart';
import '../dashboard/services/api_client.dart' as dash;

class GreenTrack extends StatelessWidget {
  const GreenTrack({super.key});

  @override
  Widget build(BuildContext context) {
    final authClient = context.read<auth.ApiClient?>();
    final authState = context.watch<AuthState?>();

    if (authClient == null || authState?.isLoggedIn != true) {
      return Scaffold(
        appBar: AppBar(title: const Text('GreenTrack')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Silakan login untuk membuka GreenTrack.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Provider<dash.ApiClient>.value(
      value: dash.ApiClient(authClient),
      child: const GreentrackList(),
    );
  }
}
