import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_list.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:proyek_uas/authentication/services/api_client.dart' as auth;

void main() {
  runApp(DashboardPage());
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
   
  @override
  Widget build(BuildContext context) {
    return MultiProvider( 
      providers:[Provider.value(value: ApiClient(auth.ApiClient()))],
      child: MaterialApp(
        home: GreentrackList(),
        )
      );
  }
}