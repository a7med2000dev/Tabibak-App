import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'repositories/consultation_repository.dart';

// A consultation written without internet, saved on the phone (FR-33).
class Draft {
  final int? id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String title;
  final String symptoms;
  final String duration;
  final String notes;
  final List<String> files; // local paths inside the app folder

  const Draft({
    this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.title,
    required this.symptoms,
    required this.duration,
    required this.notes,
    required this.files,
  });

  Map<String, Object?> toMap() => {
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'title': title,
        'symptoms': symptoms,
        'duration': duration,
        'notes': notes,
        'files': files.join('|'),
      };

  factory Draft.fromMap(Map<String, Object?> m) => Draft(
        id: m['id'] as int,
        patientId: m['patientId'] as String,
        patientName: m['patientName'] as String,
        doctorId: m['doctorId'] as String,
        doctorName: m['doctorName'] as String,
        title: m['title'] as String,
        symptoms: m['symptoms'] as String,
        duration: m['duration'] as String,
        notes: m['notes'] as String,
        files: (m['files'] as String).isEmpty ? [] : (m['files'] as String).split('|'),
      );
}

class DraftStore {
  static Database? _db;

  static Future<Database> _open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'drafts.db'),
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE drafts (id INTEGER PRIMARY KEY AUTOINCREMENT, patientId TEXT, patientName TEXT, '
        'doctorId TEXT, doctorName TEXT, title TEXT, symptoms TEXT, duration TEXT, notes TEXT, files TEXT)',
      ),
    );
    return _db!;
  }

  // Copies the picked files into the app's private folder, then saves the draft.
  static Future<void> save(Draft d) async {
    final folder = Directory(p.join((await getApplicationDocumentsDirectory()).path, 'drafts'));
    await folder.create(recursive: true);
    final copies = <String>[];
    for (final f in d.files) {
      final target = p.join(folder.path, '${DateTime.now().microsecondsSinceEpoch}_${p.basename(f)}');
      await File(f).copy(target);
      copies.add(target);
    }
    final db = await _open();
    await db.insert('drafts', Draft(
      patientId: d.patientId,
      patientName: d.patientName,
      doctorId: d.doctorId,
      doctorName: d.doctorName,
      title: d.title,
      symptoms: d.symptoms,
      duration: d.duration,
      notes: d.notes,
      files: copies,
    ).toMap());
  }

  static Future<List<Draft>> all(String patientId) async {
    final db = await _open();
    final rows = await db.query('drafts', where: 'patientId = ?', whereArgs: [patientId]);
    return rows.map(Draft.fromMap).toList();
  }

  static Future<void> delete(Draft d) async {
    for (final f in d.files) {
      final file = File(f);
      if (await file.exists()) await file.delete();
    }
    final db = await _open();
    await db.delete('drafts', where: 'id = ?', whereArgs: [d.id]);
  }

  // Called on logout so another user on the same phone never sees them.
  static Future<void> clearAll() async {
    final db = await _open();
    final rows = await db.query('drafts');
    for (final r in rows) {
      await delete(Draft.fromMap(r));
    }
  }
}

// Sends saved drafts automatically when the internet comes back.
// The server then creates a notification for the patient (no medical details).
class DraftSender {
  static final instance = DraftSender._();
  DraftSender._();

  final _repo = ConsultationRepository();
  StreamSubscription? _sub;
  bool _busy = false;

  void start() {
    _sub ??= Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) sendAll();
    });
    sendAll();
  }

  Future<int> sendAll() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _busy) return 0;
    _busy = true;
    var sent = 0;
    try {
      for (final d in await DraftStore.all(user.uid)) {
        final id = await _repo.create(
          patientName: d.patientName,
          doctorId: d.doctorId,
          doctorName: d.doctorName,
          title: d.title,
          symptoms: d.symptoms,
          duration: d.duration,
          notes: d.notes,
          fromDraft: true,
        );
        for (final f in d.files) {
          await _repo.uploadFile(
            consultationId: id,
            doctorId: d.doctorId,
            file: File(f),
            name: p.basename(f).split('_').skip(1).join('_'),
            contentType: contentTypeOf(f),
          );
        }
        await DraftStore.delete(d);
        sent++;
      }
    } catch (_) {
      // Still offline or a server error: try again on the next change.
    } finally {
      _busy = false;
    }
    return sent;
  }
}

String contentTypeOf(String path) {
  final ext = p.extension(path).toLowerCase();
  if (ext == '.pdf') return 'application/pdf';
  if (ext == '.png') return 'image/png';
  return 'image/jpeg';
}
