import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_details.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_form.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:flutter/material.dart';

class GreentrackList extends StatefulWidget {
  const GreentrackList({super.key});

  @override
  State<GreentrackList> createState() => _GreentrackListState();
}

class _GreentrackListState extends State<GreentrackList> {
  late Future<List<Greentrack>> _greentrackFuture;

  @override
  void initState() {
    super.initState();
    _greentrackFuture = context.read<ApiClient>().getGreentrackList();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getGreentrackList();
    setState(() {
      _greentrackFuture = future;
    });
    await future;
  }

  Future<void> _openForm() async {
    final api = context.read<ApiClient>();
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => GreenTrackFormPage(api: api)),
    );
    if (created == true && mounted) {
      await _reload();
    }
  }

  static const Color darkGreen = Color(0xFF244C36);
  static const Color sage = Color(0xFF527A52);
  static const Color mint = Color(0xFFE9FFED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mint,
      appBar: AppBar(
        title: const Center(
          child: Text(
            "Daftar Pemain Greentrack",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: mint,
            ),
          ),
        ),
        backgroundColor: darkGreen,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<List<Greentrack>>(
        future: _greentrackFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Terjadi Error Saat Meload Greentrack Mu! :(\n$error",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      style: FilledButton.styleFrom(
                        backgroundColor: sage,
                        foregroundColor: mint,
                      ),
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final greentrackList = snapshot.data ?? const <Greentrack>[];
          if (greentrackList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Belum terdapat pemain Greentrack",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                  ),
                  const Text(
                    "Jadilah Yang pertama Bergabung Greentrack!",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _openForm,
                    style: FilledButton.styleFrom(
                      backgroundColor: sage,
                      foregroundColor: mint,
                    ),
                    child: const Text(
                      "Gabung Greentrack",
                      style: TextStyle(fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              itemCount: greentrackList.length + 1,
              itemBuilder: (context, index) {
                if (index == greentrackList.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: FilledButton.icon(
                        onPressed: _openForm,
                        style: FilledButton.styleFrom(
                          backgroundColor: sage,
                          foregroundColor: mint,
                        ),
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text(
                          "Gabung atau Tambah Greentrack",
                          style: TextStyle(fontWeight: FontWeight.w400),
                        ),
                      ),
                    ),
                  );
                }

                final item = greentrackList[index];
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(
                    "${item.greentrackNickname} - ${item.currentLevel}",
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  trailing: Text(
                    "Lvl. ${item.levelNumber}",
                    style: const TextStyle(
                      color: darkGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GreentrackDetails(item),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
