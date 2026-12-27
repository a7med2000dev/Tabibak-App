import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/repositories/appointment_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/clinic_repository.dart';
import '../data/repositories/consultation_repository.dart';
import '../data/repositories/misc_repository.dart';
import 'session.dart';

// Repositories
final authRepoProvider = Provider((ref) => AuthRepository());
final clinicRepoProvider = Provider((ref) => ClinicRepository());
final appointmentRepoProvider = Provider((ref) => AppointmentRepository());
final consultationRepoProvider = Provider((ref) => ConsultationRepository());
final notificationRepoProvider = Provider((ref) => NotificationRepository());
final adminRepoProvider = Provider((ref) => AdminRepository());
final aiRepoProvider = Provider((ref) => AiRepository());

// Session (set in main.dart)
final sessionProvider = Provider<Session>((ref) => throw UnimplementedError());

// Internet status
final onlineProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map((r) => !r.contains(ConnectivityResult.none));
});

// Clinics and doctors
final clinicsProvider = StreamProvider((ref) => ref.watch(clinicRepoProvider).clinics());
final clinicProvider = StreamProvider.family<ClinicDoc?, String>((ref, id) => ref.watch(clinicRepoProvider).clinic(id));
final clinicDoctorsProvider =
    StreamProvider.family<List<DoctorDoc>, String>((ref, id) => ref.watch(clinicRepoProvider).doctorsOfClinic(id));
final allDoctorsProvider = StreamProvider((ref) => ref.watch(clinicRepoProvider).allDoctors());
final activeDoctorsProvider = StreamProvider((ref) => ref.watch(clinicRepoProvider).allDoctors(status: 'active'));
final doctorProvider = StreamProvider.family<DoctorDoc?, String>((ref, id) => ref.watch(clinicRepoProvider).doctor(id));
final clinicsTodayProvider = StreamProvider((ref) => ref.watch(clinicRepoProvider).clinicsAvailableToday());
final doctorsTodayProvider = StreamProvider((ref) => ref.watch(clinicRepoProvider).doctorsAvailableToday());

class SlotQuery {
  final String doctorId;
  final DateTime day;
  const SlotQuery(this.doctorId, this.day);

  @override
  bool operator ==(Object other) =>
      other is SlotQuery && other.doctorId == doctorId && dayKey(other.day) == dayKey(day);

  @override
  int get hashCode => Object.hash(doctorId, dayKey(day));
}

final slotsProvider =
    StreamProvider.family<List<SlotDoc>, SlotQuery>((ref, q) => ref.watch(clinicRepoProvider).slotsOfDoctor(q.doctorId, q.day));

// Patient
final myAppointmentsProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(appointmentRepoProvider).ofPatient(uid);
});
final myConsultationsProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(consultationRepoProvider).ofPatient(uid);
});
final appointmentProvider =
    StreamProvider.family<AppointmentDoc?, String>((ref, id) => ref.watch(appointmentRepoProvider).one(id));
final consultationProvider =
    StreamProvider.family<ConsultationDoc?, String>((ref, id) => ref.watch(consultationRepoProvider).one(id));
final messagesProvider =
    StreamProvider.family<List<MessageDoc>, String>((ref, id) => ref.watch(consultationRepoProvider).messages(id));
final notificationsProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(notificationRepoProvider).ofUser(uid);
});

// Doctor
final doctorConsultationsProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(consultationRepoProvider).ofDoctor(uid);
});
final doctorAppointmentsProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(appointmentRepoProvider).ofDoctor(uid);
});

// Admin
final adminClinicIdProvider = StreamProvider((ref) {
  final uid = ref.watch(sessionProvider).uid;
  return ref.watch(adminRepoProvider).myClinicId(uid);
});
final clinicAppointmentsProvider =
    StreamProvider.family<List<AppointmentDoc>, String>((ref, id) => ref.watch(appointmentRepoProvider).ofClinic(id));
final usersProvider = StreamProvider((ref) => ref.watch(adminRepoProvider).users());
