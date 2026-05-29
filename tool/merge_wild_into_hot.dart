// Jednorazowy skrypt: przenosi zadania z wild.json do hot.json
// (poziom 3 -> poziom 2), nadając nowe ID h_### i level "hot".
// Uruchom z katalogu projektu:  dart run tool/merge_wild_into_hot.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final hotFile = File('assets/content/pl/hot.json');
  final wildFile = File('assets/content/pl/wild.json');

  final hot = (json.decode(hotFile.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  final wild = (json.decode(wildFile.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  var next = hot.length + 1; // h_001..h_034 -> kontynuuj od h_035
  for (final task in wild) {
    final moved = Map<String, dynamic>.from(task);
    moved['id'] = 'h_${next.toString().padLeft(3, '0')}';
    moved['level'] = 'hot';
    hot.add(moved);
    next++;
  }

  const encoder = JsonEncoder.withIndent('  ');
  hotFile.writeAsStringSync('${encoder.convert(hot)}\n');
  stdout.writeln('hot.json: ${hot.length} zadań (dołączono ${wild.length}).');
}
