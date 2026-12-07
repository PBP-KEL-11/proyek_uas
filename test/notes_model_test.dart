import 'package:flutter_test/flutter_test.dart';
import 'package:proyek_uas/notes/note.dart';

void main() {
  test('Model Note cocok dengan JSON DRF', () {
    final note = Note.fromJson({'id': 1, 'plant_name':'Cabai', 'title':'Daun',
      'category':'sayur', 'status':'growing', 'planting_method':'direct_sow',
      'planted_date':'2026-10-14', 'location':'Balkon', 'content':'Sehat', 'image':null});
    expect(note.id,1);
    expect(note.toJson()['plant_name'],'Cabai');
    expect(note.toJson()['planting_method'],'direct_sow');
    expect(note.toJson().containsKey('id'),false);
    expect(statuses.keys.length,5);
    expect(methods.keys.length,3);
  });
}
