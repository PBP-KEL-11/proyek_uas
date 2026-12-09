import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_details.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';

void main() {
  runApp(DashboardPage());
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

   
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: GreentrackDetails(),
      );
  }
}