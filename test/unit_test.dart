import 'package:flutter_test/flutter_test.dart';
import 'package:tabibak/core/format.dart';
import 'package:tabibak/core/validators.dart';
import 'package:tabibak/data/file_prep.dart';
import 'package:tabibak/data/models.dart';
import 'package:tabibak/data/statuses.dart';

void main() {
  group('validators', () {
    test('email', () {
      expect(isValidEmail('sara@example.com'), isTrue);
      expect(isValidEmail(' sara@example.com '), isTrue);
      expect(isValidEmail('sara@'), isFalse);
      expect(isValidEmail('sara example.com'), isFalse);
      expect(isValidEmail(''), isFalse);
    });

    test('password: 8 characters with a number', () {
      expect(isStrongPassword('abcdefg1'), isTrue);
      expect(isStrongPassword('abcdefgh'), isFalse);
      expect(isStrongPassword('abc1'), isFalse);
    });
  });

  group('file validation (FR-22)', () {
    test('accepts PDF, JPEG and PNG up to 10 MB', () {
      expect(checkFile('report.pdf', 1000), FileCheck.ok);
      expect(checkFile('x-ray.JPG', 5 * 1024 * 1024), FileCheck.ok);
      expect(checkFile('scan.png', maxFileBytes), FileCheck.ok);
    });

    test('rejects other types', () {
      expect(checkFile('report.docx', 1000), FileCheck.badType);
      expect(checkFile('virus.exe', 1000), FileCheck.badType);
      expect(checkFile('noextension', 1000), FileCheck.badType);
    });

    test('rejects files over 10 MB', () {
      expect(checkFile('big.pdf', maxFileBytes + 1), FileCheck.tooBig);
    });
  });

  group('status mapping', () {
    test('consultation statuses use the exact Firestore values', () {
      expect(consultationStatusFrom('submitted'), ConsultationStatus.submitted);
      expect(consultationStatusFrom('under_review'), ConsultationStatus.underReview);
      expect(consultationStatusFrom('waiting_for_patient'), ConsultationStatus.waitingForPatient);
      expect(consultationStatusFrom('answered'), ConsultationStatus.answered);
      expect(consultationStatusFrom('appointment_recommended'), ConsultationStatus.appointmentRecommended);
      expect(consultationStatusFrom('closed'), ConsultationStatus.closed);
    });

    test('appointment statuses use the exact Firestore values', () {
      expect(appointmentStatusFrom('pending'), AppointmentStatus.pending);
      expect(appointmentStatusFrom('confirmed'), AppointmentStatus.confirmed);
      expect(appointmentStatusFrom('cancelled'), AppointmentStatus.cancelled);
      expect(appointmentStatusFrom('completed'), AppointmentStatus.completed);
      expect(appointmentStatusFrom('no_show'), AppointmentStatus.noShow);
    });
  });

  group('Arabic time format', () {
    test('uses ص and م', () {
      expect(timeText(DateTime(2026, 1, 1, 9, 5)), '9:05 ص');
      expect(timeText(DateTime(2026, 1, 1, 13, 30)), '1:30 م');
      expect(timeText(DateTime(2026, 1, 1, 0, 0)), '12:00 ص');
      expect(timeText(DateTime(2026, 1, 1, 12, 0)), '12:00 م');
    });
  });
}
