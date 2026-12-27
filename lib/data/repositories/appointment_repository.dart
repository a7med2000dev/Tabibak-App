import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/firebase_setup.dart';
import '../models.dart';

class AppointmentRepository {
  final _db = FirebaseFirestore.instance;
  final _fn = FirebaseFunctions.instanceFor(region: functionsRegion);

  Stream<List<AppointmentDoc>> ofPatient(String uid) {
    return _db
        .collection('appointments')
        .where('patientId', isEqualTo: uid)
        .orderBy('start', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AppointmentDoc.fromDoc).toList());
  }

  Stream<List<AppointmentDoc>> ofDoctor(String uid) {
    return _db
        .collection('appointments')
        .where('doctorId', isEqualTo: uid)
        .orderBy('start')
        .snapshots()
        .map((s) => s.docs.map(AppointmentDoc.fromDoc).toList());
  }

  Stream<List<AppointmentDoc>> ofClinic(String clinicId) {
    return _db
        .collection('appointments')
        .where('clinicId', isEqualTo: clinicId)
        .orderBy('start')
        .snapshots()
        .map((s) => s.docs.map(AppointmentDoc.fromDoc).toList());
  }

  Stream<AppointmentDoc?> one(String id) {
    return _db.collection('appointments').doc(id).snapshots().map((d) => d.exists ? AppointmentDoc.fromDoc(d) : null);
  }

  // Runs in a Cloud Function with a Firestore transaction (no double booking).
  Future<String> book(String slotId, String reason, {String? consultationId}) async {
    final res = await _fn.httpsCallable('bookAppointment').call({
      'slotId': slotId,
      'reason': reason,
      'consultationId': ?consultationId,
    });
    return (res.data as Map)['appointmentId'] as String;
  }

  Future<void> cancel(String id) async {
    await _fn.httpsCallable('cancelAppointment').call({'appointmentId': id});
  }

  // Admin: confirm, cancel, completed, no_show
  Future<void> setStatus(String id, String status) async {
    await _fn.httpsCallable('setAppointmentStatus').call({'appointmentId': id, 'status': status});
  }
}
