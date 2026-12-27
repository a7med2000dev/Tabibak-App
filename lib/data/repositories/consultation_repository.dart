import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/firebase_setup.dart';
import '../models.dart';

class ConsultationRepository {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _fn = FirebaseFunctions.instanceFor(region: functionsRegion);

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<ConsultationDoc>> ofPatient(String uid) {
    return _db
        .collection('consultations')
        .where('patientId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ConsultationDoc.fromDoc).toList());
  }

  Stream<List<ConsultationDoc>> ofDoctor(String uid) {
    return _db
        .collection('consultations')
        .where('doctorId', isEqualTo: uid)
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map(ConsultationDoc.fromDoc).toList());
  }

  Stream<ConsultationDoc?> one(String id) {
    return _db.collection('consultations').doc(id).snapshots().map((d) => d.exists ? ConsultationDoc.fromDoc(d) : null);
  }

  Stream<List<MessageDoc>> messages(String id) {
    return _db
        .collection('consultations')
        .doc(id)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map(MessageDoc.fromDoc).toList());
  }

  Stream<List<FileDoc>> files(String consultationId, String ownerId) {
    return _db
        .collection('medicalFiles')
        .where('consultationId', isEqualTo: consultationId)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((s) => s.docs.map(FileDoc.fromDoc).toList());
  }

  Stream<List<FileDoc>> filesForDoctor(String consultationId, String doctorId) {
    return _db
        .collection('medicalFiles')
        .where('consultationId', isEqualTo: consultationId)
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((s) => s.docs.map(FileDoc.fromDoc).toList());
  }

  // Creates the consultation and returns its id.
  Future<String> create({
    required String patientName,
    required String doctorId,
    required String doctorName,
    required String title,
    required String symptoms,
    required String duration,
    required String notes,
    bool fromDraft = false,
  }) async {
    final ref = _db.collection('consultations').doc();
    await ref.set({
      'fromDraft': fromDraft,
      'patientId': _uid,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'title': title,
      'symptoms': symptoms,
      'duration': duration,
      'notes': notes,
      'status': 'submitted',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // Resumable upload to a private path. Returns progress through onProgress.
  Future<void> uploadFile({
    required String consultationId,
    required String doctorId,
    required File file,
    required String name,
    required String contentType,
    void Function(double)? onProgress,
  }) async {
    final path = 'medical/$_uid/$consultationId/${DateTime.now().millisecondsSinceEpoch}_$name';
    final task = _storage.ref(path).putFile(file, SettableMetadata(contentType: contentType));
    task.snapshotEvents.listen((s) {
      if (s.totalBytes > 0) onProgress?.call(s.bytesTransferred / s.totalBytes);
    });
    await task;
    await _db.collection('medicalFiles').add({
      'ownerId': _uid,
      'doctorId': doctorId,
      'consultationId': consultationId,
      'storagePath': path,
      'name': name,
      'contentType': contentType,
      'size': await file.length(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Reads the private file through the security rules (no public download link).
  Future<Uint8List> fileBytes(String storagePath) async {
    final data = await _storage.ref(storagePath).getData(10 * 1024 * 1024);
    return data!;
  }

  Future<void> sendMessage(String consultationId, String text, String role) async {
    await _db.collection('consultations').doc(consultationId).collection('messages').add({
      'senderId': _uid,
      'senderRole': role,
      'text': text.trim(),
      'kind': 'message',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Doctor actions run in a Cloud Function (status transitions + notification).
  // action: start_review, reply, request_info, recommend_visit, close
  Future<void> doctorAction(String consultationId, String action, {String text = ''}) async {
    await _fn.httpsCallable('consultationAction').call({
      'consultationId': consultationId,
      'action': action,
      'text': text,
    });
  }
}
