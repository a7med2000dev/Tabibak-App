import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../core/firebase_setup.dart';
import '../models.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ClinicRepository {
  final _db = FirebaseFirestore.instance;
  final _fn = FirebaseFunctions.instanceFor(region: functionsRegion);

  Stream<List<ClinicDoc>> clinics() {
    return _db.collection('clinics').orderBy('name').snapshots().map((s) => s.docs.map(ClinicDoc.fromDoc).toList());
  }

  Stream<ClinicDoc?> clinic(String id) {
    return _db.collection('clinics').doc(id).snapshots().map((d) => d.exists ? ClinicDoc.fromDoc(d) : null);
  }

  Stream<List<DoctorDoc>> doctorsOfClinic(String clinicId) {
    return _db
        .collection('doctorProfiles')
        .where('clinicId', isEqualTo: clinicId)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((s) => s.docs.map(DoctorDoc.fromDoc).toList());
  }

  Stream<List<DoctorDoc>> allDoctors({String? status}) {
    Query<Map<String, dynamic>> q = _db.collection('doctorProfiles');
    if (status != null) q = q.where('status', isEqualTo: status);
    return q.snapshots().map((s) => s.docs.map(DoctorDoc.fromDoc).toList());
  }

  Stream<DoctorDoc?> doctor(String uid) {
    return _db.collection('doctorProfiles').doc(uid).snapshots().map((d) => d.exists ? DoctorDoc.fromDoc(d) : null);
  }

  // Free slots for one doctor on one day.
  Stream<List<SlotDoc>> slotsOfDoctor(String doctorId, DateTime day) {
    return _db
        .collection('timeSlots')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: dayKey(day))
        .orderBy('start')
        .snapshots()
        .map((s) => s.docs.map(SlotDoc.fromDoc).where((x) => x.active).toList());
  }

  Stream<SlotDoc?> slot(String id) {
    return _db.collection('timeSlots').doc(id).snapshots().map((d) => d.exists ? SlotDoc.fromDoc(d) : null);
  }

  // Clinic ids that have at least one free slot today (FR-32).
  Stream<Set<String>> clinicsAvailableToday() {
    return _db
        .collection('timeSlots')
        .where('date', isEqualTo: dayKey(DateTime.now()))
        .where('available', isEqualTo: true)
        .where('active', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((d) => (d.data()['clinicId'] ?? '') as String).toSet());
  }

  Stream<Set<String>> doctorsAvailableToday() {
    return _db
        .collection('timeSlots')
        .where('date', isEqualTo: dayKey(DateTime.now()))
        .where('available', isEqualTo: true)
        .where('active', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map((d) => (d.data()['doctorId'] ?? '') as String).toSet());
  }

  // Admin
  Future<void> updateClinic(String id, Map<String, dynamic> data) async {
    await _db.collection('clinics').doc(id).update({
      ...data,
      'infoUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createSlot(String doctorId, DateTime start, int minutes) async {
    await _fn.httpsCallable('createSlot').call({
      'doctorId': doctorId,
      'start': start.millisecondsSinceEpoch,
      'minutes': minutes,
    });
  }

  Future<void> setSlotActive(String slotId, bool active) async {
    await _fn.httpsCallable('setSlotActive').call({'slotId': slotId, 'active': active});
  }

  Future<void> inviteDoctor(Map<String, dynamic> data) async {
    await _fn.httpsCallable('inviteDoctor').call(data);
  }

  // Admin: activate or suspend a doctor or a patient.
  Future<void> setUserStatus(String uid, String status) async {
    await _fn.httpsCallable('setUserStatus').call({'uid': uid, 'status': status});
  }

  Future<void> updateDoctorBio(String uid, String bio) async {
    await _db.collection('doctorProfiles').doc(uid).update({
      'bio': bio,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
