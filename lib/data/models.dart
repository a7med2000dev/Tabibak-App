import 'package:cloud_firestore/cloud_firestore.dart';

import 'statuses.dart';

DateTime _date(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

class AppUserDoc {
  final String uid;
  final String role;
  final String status;
  final String displayName;
  final String email;

  const AppUserDoc({
    required this.uid,
    required this.role,
    required this.status,
    required this.displayName,
    required this.email,
  });

  factory AppUserDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUserDoc(
      uid: doc.id,
      role: d['role'] ?? 'patient',
      status: d['status'] ?? 'active',
      displayName: d['displayName'] ?? '',
      email: d['email'] ?? '',
    );
  }

  AccountStatus get accountStatus {
    if (status == 'suspended') return AccountStatus.suspended;
    if (status == 'pending_verification') return AccountStatus.pendingVerification;
    return AccountStatus.active;
  }

  String get initials {
    final parts = displayName.replaceAll('د.', '').trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0];
    return '${parts[0][0]}.${parts[1][0]}';
  }
}

class ClinicDoc {
  final String id;
  final String name;
  final bool isFieldPoint;
  final String area;
  final String address;
  final String workingHours;
  final String phone;
  final double? lat;
  final double? lng;
  final DateTime infoUpdatedAt;

  const ClinicDoc({
    required this.id,
    required this.name,
    required this.isFieldPoint,
    required this.area,
    required this.address,
    required this.workingHours,
    required this.phone,
    required this.infoUpdatedAt,
    this.lat,
    this.lng,
  });

  factory ClinicDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final loc = d['location'];
    return ClinicDoc(
      id: doc.id,
      name: d['name'] ?? '',
      isFieldPoint: d['clinicType'] == 'field_medical_point',
      area: d['area'] ?? '',
      address: d['address'] ?? '',
      workingHours: d['workingHours'] ?? '',
      phone: d['phone'] ?? '',
      lat: loc is GeoPoint ? loc.latitude : null,
      lng: loc is GeoPoint ? loc.longitude : null,
      infoUpdatedAt: _date(d['infoUpdatedAt']),
    );
  }
}

class DoctorDoc {
  final String uid;
  final String name;
  final String specialty;
  final String clinicId;
  final String clinicName;
  final String bio;
  final String license;
  final int experience;
  final String status;

  const DoctorDoc({
    required this.uid,
    required this.name,
    required this.specialty,
    required this.clinicId,
    required this.clinicName,
    required this.bio,
    required this.license,
    required this.experience,
    required this.status,
  });

  factory DoctorDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return DoctorDoc(
      uid: doc.id,
      name: d['name'] ?? '',
      specialty: d['specialty'] ?? '',
      clinicId: d['clinicId'] ?? '',
      clinicName: d['clinicName'] ?? '',
      bio: d['bio'] ?? '',
      license: d['license'] ?? '',
      experience: (d['experience'] ?? 0) as int,
      status: d['status'] ?? 'pending_verification',
    );
  }

  String get initials {
    final parts = name.replaceAll('د.', '').trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0];
    return '${parts[0][0]}.${parts[1][0]}';
  }

  AccountStatus get accountStatus {
    if (status == 'suspended') return AccountStatus.suspended;
    if (status == 'active') return AccountStatus.active;
    return AccountStatus.pendingVerification;
  }
}

class SlotDoc {
  final String id;
  final String doctorId;
  final String clinicId;
  final DateTime start;
  final DateTime end;
  final bool available;
  final bool active;

  const SlotDoc({
    required this.id,
    required this.doctorId,
    required this.clinicId,
    required this.start,
    required this.end,
    required this.available,
    required this.active,
  });

  factory SlotDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return SlotDoc(
      id: doc.id,
      doctorId: d['doctorId'] ?? '',
      clinicId: d['clinicId'] ?? '',
      start: _date(d['start']),
      end: _date(d['end']),
      available: d['available'] ?? false,
      active: d['active'] ?? true,
    );
  }
}

class AppointmentDoc {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String clinicId;
  final String clinicName;
  final DateTime start;
  final String reason;
  final AppointmentStatus status;
  final String? consultationId;

  const AppointmentDoc({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.clinicId,
    required this.clinicName,
    required this.start,
    required this.reason,
    required this.status,
    this.consultationId,
  });

  factory AppointmentDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppointmentDoc(
      id: doc.id,
      patientId: d['patientId'] ?? '',
      patientName: d['patientName'] ?? '',
      doctorId: d['doctorId'] ?? '',
      doctorName: d['doctorName'] ?? '',
      clinicId: d['clinicId'] ?? '',
      clinicName: d['clinicName'] ?? '',
      start: _date(d['start']),
      reason: d['reason'] ?? '',
      status: appointmentStatusFrom(d['status']),
      consultationId: d['consultationId'],
    );
  }
}

class ConsultationDoc {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String title;
  final String symptoms;
  final String duration;
  final String notes;
  final ConsultationStatus status;
  final DateTime createdAt;

  const ConsultationDoc({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.title,
    required this.symptoms,
    required this.duration,
    required this.notes,
    required this.status,
    required this.createdAt,
  });

  factory ConsultationDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ConsultationDoc(
      id: doc.id,
      patientId: d['patientId'] ?? '',
      patientName: d['patientName'] ?? '',
      doctorId: d['doctorId'] ?? '',
      doctorName: d['doctorName'] ?? '',
      title: d['title'] ?? '',
      symptoms: d['symptoms'] ?? '',
      duration: d['duration'] ?? '',
      notes: d['notes'] ?? '',
      status: consultationStatusFrom(d['status']),
      createdAt: _date(d['createdAt']),
    );
  }
}

class MessageDoc {
  final String id;
  final String senderId;
  final String senderRole;
  final String text;
  final String kind;
  final DateTime createdAt;

  const MessageDoc({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.text,
    required this.kind,
    required this.createdAt,
  });

  factory MessageDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return MessageDoc(
      id: doc.id,
      senderId: d['senderId'] ?? '',
      senderRole: d['senderRole'] ?? '',
      text: d['text'] ?? '',
      kind: d['kind'] ?? 'message',
      createdAt: _date(d['createdAt']),
    );
  }
}

class FileDoc {
  final String id;
  final String name;
  final String storagePath;
  final String contentType;
  final int size;

  const FileDoc({
    required this.id,
    required this.name,
    required this.storagePath,
    required this.contentType,
    required this.size,
  });

  factory FileDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return FileDoc(
      id: doc.id,
      name: d['name'] ?? '',
      storagePath: d['storagePath'] ?? '',
      contentType: d['contentType'] ?? '',
      size: (d['size'] ?? 0) as int,
    );
  }

  bool get isImage => contentType.startsWith('image/');
}

class NotificationDoc {
  final String id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  const NotificationDoc({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  factory NotificationDoc.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return NotificationDoc(
      id: doc.id,
      type: d['type'] ?? '',
      title: d['title'] ?? '',
      body: d['body'] ?? '',
      read: d['read'] ?? false,
      createdAt: _date(d['createdAt']),
    );
  }
}

class AiMessage {
  final String role;
  final String text;
  final bool emergency;
  final List<String> doctorIds;

  const AiMessage({required this.role, required this.text, this.emergency = false, this.doctorIds = const []});
}

ConsultationStatus consultationStatusFrom(dynamic v) {
  switch (v) {
    case 'under_review':
      return ConsultationStatus.underReview;
    case 'waiting_for_patient':
      return ConsultationStatus.waitingForPatient;
    case 'answered':
      return ConsultationStatus.answered;
    case 'appointment_recommended':
      return ConsultationStatus.appointmentRecommended;
    case 'closed':
      return ConsultationStatus.closed;
    default:
      return ConsultationStatus.submitted;
  }
}

AppointmentStatus appointmentStatusFrom(dynamic v) {
  switch (v) {
    case 'confirmed':
      return AppointmentStatus.confirmed;
    case 'cancelled':
      return AppointmentStatus.cancelled;
    case 'completed':
      return AppointmentStatus.completed;
    case 'no_show':
      return AppointmentStatus.noShow;
    default:
      return AppointmentStatus.pending;
  }
}
