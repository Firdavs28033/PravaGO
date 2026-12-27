import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:pravago/app/config/app_config.dart';
import 'package:pravago/core/content/content_database.dart';
import 'package:pravago/core/content/content_pack_service.dart';
import 'package:pravago/core/content/pack_verifier.dart';

import 'pack_signer.dart';
import 'pump_app.dart';

/// [SYNTHETIC] scenes: made-up traffic, drawn with plain boxes.
const sceneTwoSteps = {
  'kind': 'signal',
  'lights': ['Rr', 'G'],
  'cars': [
    {
      'id': 'sedan',
      'paths': ['M555 540V490Q555 415 635 415H1010'],
      'w': 88,
      'stage': 2,
    },
    {
      'id': 'blue',
      'paths': ['M690 205H-110'],
      'w': 88,
      'stage': 1,
      'hue': 55,
    },
  ],
  'flags': ['crossBottom', 'signPriority'],
};
const sceneRoutes = {
  'kind': 'officer',
  'officer': {'pose': 'front-up', 'x': 416, 'y': 320, 'w': 185},
  'cars': [
    {
      'id': 'sedan',
      'paths': ['M485 540V-110', 'M485 540V350Q485 205 340 205H-110'],
      'w': 99,
      'go': true,
      'delay': 0.25,
    },
  ],
  'routes': ['straight', 'left'],
  'flags': <String>[],
};

/// A coloured box as an encoded picture.
Future<Uint8List> boxPicture(int width, int height, int argb) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = ui.Color(argb),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

Future<Map<String, Uint8List>> testSprites() async => {
  'sedan': await boxPicture(200, 100, 0xFFB91C1C),
  'blue': await boxPicture(200, 100, 0xFF2563EB),
  'tree': await boxPicture(100, 100, 0xFF16A34A),
  'sign-priority': await boxPicture(100, 100, 0xFFFACC15),
  'gai-front-up': await boxPicture(160, 144, 0xFF1E293B),
};

/// The dev starter pack upgraded to schema 5. In the first ticket:
/// 1 = two steps, with a picture; 2 = no animation; 3 = made for a newer app;
/// 4 = a picture is missing; 5 = two routes, no picture. All others: two steps.
Future<RawPack> buildAnimatedPack(PackSigner signer, {int version = 9}) async {
  final dir = Directory.systemTemp.createTempSync('animated_pack');
  final file = File('${dir.path}/p.sqlite')
    ..writeAsBytesSync(File('assets/content/dev/4.sqlite').readAsBytesSync());
  final db = ContentDatabase(NativeDatabase(file), schemaVersion: 4);
  try {
    for (final sql in [
      'CREATE TABLE animations (revision_id TEXT PRIMARY KEY, scene TEXT NOT '
          'NULL, note_uz_latn TEXT NOT NULL, note_uz_cyrl TEXT NOT NULL, '
          'note_ru TEXT NOT NULL)',
      'CREATE TABLE animation_sprites (name TEXT PRIMARY KEY, data BLOB NOT '
          'NULL)',
    ]) {
      await db.customStatement(sql);
    }
    await db.customStatement(
      'INSERT INTO animations SELECT revision_id, ?, ?, ?, ? FROM questions',
      [
        jsonEncode(sceneTwoSteps),
        '[SYNTHETIC] izoh',
        '[SYNTHETIC] изоҳ',
        '[SYNTHETIC] пояснение',
      ],
    );
    final sprites = await testSprites();
    for (final e in sprites.entries) {
      await db.customStatement('INSERT INTO animation_sprites VALUES (?, ?)', [
        e.key,
        e.value,
      ]);
    }
    final ticket = [
      for (final r in await db.rows(
        'SELECT revision_id FROM ticket_items WHERE ticket_id = (SELECT id '
        "FROM tickets WHERE category_code = 'B' ORDER BY code LIMIT 1) "
        'ORDER BY position',
      ))
        r.read<String>('revision_id'),
    ];
    Future<void> scene(int i, Map<String, Object?> value) => db.customStatement(
      'UPDATE animations SET scene = ? WHERE revision_id = ?',
      [jsonEncode(value), ticket[i]],
    );
    await db.customStatement('DELETE FROM animations WHERE revision_id = ?', [
      ticket[1],
    ]);
    await scene(2, {
      ...sceneTwoSteps,
      'flags': ['flyingCars'],
    });
    await scene(3, {...sceneTwoSteps, 'sign': 'sign-nowhere'});
    await scene(4, sceneRoutes);
    await db.customStatement(
      "DELETE FROM question_media WHERE role = 'stem' AND revision_id IN "
      '(?, ?, ?, ?, ?)',
      ticket.take(5).toList(),
    );
    await db.customStatement(
      'INSERT INTO question_media SELECT t.revision_id, '
      "(SELECT id FROM media ORDER BY id LIMIT 1), 'stem' FROM questions t "
      'WHERE t.revision_id IN (?, ?, ?, ?)',
      ticket.take(4).toList(),
    );
    await db.customStatement('PRAGMA user_version = 5');
  } finally {
    await db.close();
  }
  final bytes = file.readAsBytesSync();
  dir.deleteSync(recursive: true);
  return signer.pack(version, bytes, schema: 5, unreviewed: true);
}

/// Service that trusts [signer] and bundles [pack].
ContentPackService packServiceFor(
  PackSigner signer,
  RawPack pack, {
  required Directory dir,
}) => ContentPackService(
  verifier: PackVerifier(
    rootPublicKeys: {PackSigner.rootKeyId: signer.rootPublicKey},
  ),
  channel: 'dev',
  allowSynthetic: true,
  allowUnreviewed: true,
  appVersion: kAppVersion,
  floorStore: MemoryPackFloorStore(),
  directory: () async => dir,
  bundled: _Bundle(pack),
  clock: () => testNow,
);

class _Bundle implements BundledPackSource {
  const _Bundle(this.pack);

  final RawPack pack;

  @override
  Future<RawPack?> load() async => pack;
}
