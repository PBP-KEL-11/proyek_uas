import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyek_uas/api/api_client.dart';
import 'package:proyek_uas/api/plant_api.dart';
import 'package:proyek_uas/pages/plant_page.dart';

Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'C:/Users/Hafiz/flutter';
  final dir = Directory('$root/bin/cache/artifacts/material_fonts');
  final loader = FontLoader('Roboto');
  for (final name in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']) {
    final file = File('${dir.path}/$name');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
}

class _FakeApiClient extends ApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/api/plants/') {
      return {
        'count': 2,
        'results': [
          {
            'id': 1,
            'common_name': 'Aloe Vera',
            'scientific_name': ['Aloe vera'],
            'family': 'Asphodelaceae',
            'genus': 'Aloe',
            'default_image': null,
          },
          {
            'id': 2,
            'common_name': 'Rose',
            'scientific_name': ['Rosa'],
            'family': 'Rosaceae',
            'genus': 'Rosa',
            'default_image': null,
          },
        ],
      };
    }
    if (path == '/api/plants/species/1/') {
      return {
        'id': 1,
        'common_name': 'Aloe Vera',
        'scientific_name': ['Aloe vera'],
        'family': 'Asphodelaceae',
        'genus': 'Aloe',
        'watering': 'Average',
        'watering_general_benchmark': {'value': '"7-10"', 'unit': 'days'},
        'sunlight': ['full sun', 'part shade'],
        'indoor': false,
        'poisonous': false,
        'edible': false,
        'cycle': 'Perennial',
        'care_level': 'Medium',
        'description': 'Aloe vera is a succulent plant species.',
        'default_image': null,
      };
    }
    throw const ApiException(404, 'not found');
  }

  @override
  Future<dynamic> post(String path, {Object? body}) async => {'created': true};
}

void main() {
  testWidgets('PlantPage filter + detail render at 390 width', (tester) async {
    await _loadRoboto();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
        home: PlantPage(api: PlantApi(client: _FakeApiClient())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aloe Vera'), findsOneWidget);

    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Tanaman'), findsOneWidget);

    await tester.tap(find.text('Teduh sebagian'));
    await tester.pump();
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    expect(find.text('Teduh sebagian'), findsOneWidget);

    await tester.tap(find.text('Aloe Vera'));
    await tester.pumpAndSettle();

    expect(find.text('Penyiraman'), findsOneWidget);
    expect(find.text('Frekuensi siram'), findsOneWidget);
    expect(find.text('7-10 hari'), findsOneWidget);
    expect(find.text('Matahari penuh, Teduh sebagian'), findsOneWidget);
    expect(find.text('Tentang tanaman'), findsOneWidget);
  });
}
