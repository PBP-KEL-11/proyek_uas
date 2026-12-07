import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_admin_list.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';

void main() {
  runApp(DashboardPage(ApiClient()));
}

class DashboardPage extends StatelessWidget {
  final ApiClient apiClient;
  const DashboardPage(this.apiClient,{super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: apiClient)
      ],
      child: MaterialApp(
        home: GreentrackList(),
      ),
      );
  }
}