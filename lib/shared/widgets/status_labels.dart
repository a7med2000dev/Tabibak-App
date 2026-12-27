import 'package:flutter/widgets.dart';

import '../../core/l10n.dart';
import '../../data/statuses.dart';
import 'status_chip.dart';

StatusChip consultationChip(BuildContext context, ConsultationStatus status) {
  final t = context.t;
  switch (status) {
    case ConsultationStatus.submitted:
      return StatusChip(text: t.statusSubmitted, color: ChipColor.amber);
    case ConsultationStatus.underReview:
      return StatusChip(text: t.statusUnderReview, color: ChipColor.info);
    case ConsultationStatus.waitingForPatient:
      return StatusChip(text: t.statusWaitingForPatient, color: ChipColor.coral);
    case ConsultationStatus.answered:
      return StatusChip(text: t.statusAnswered, color: ChipColor.green);
    case ConsultationStatus.appointmentRecommended:
      return StatusChip(text: t.statusRecommended, color: ChipColor.teal);
    case ConsultationStatus.closed:
      return StatusChip(text: t.statusClosed, color: ChipColor.grey);
  }
}

StatusChip appointmentChip(BuildContext context, AppointmentStatus status) {
  final t = context.t;
  switch (status) {
    case AppointmentStatus.pending:
      return StatusChip(text: t.statusPending, color: ChipColor.amber);
    case AppointmentStatus.confirmed:
      return StatusChip(text: t.statusConfirmed, color: ChipColor.green);
    case AppointmentStatus.cancelled:
      return StatusChip(text: t.statusCancelled, color: ChipColor.red);
    case AppointmentStatus.completed:
      return StatusChip(text: t.statusCompleted, color: ChipColor.grey);
    case AppointmentStatus.noShow:
      return StatusChip(text: t.statusNoShow, color: ChipColor.red);
  }
}

StatusChip accountChip(BuildContext context, AccountStatus status) {
  final t = context.t;
  switch (status) {
    case AccountStatus.active:
      return StatusChip(text: t.statusActive, color: ChipColor.green);
    case AccountStatus.suspended:
      return StatusChip(text: t.statusSuspended, color: ChipColor.red);
    case AccountStatus.pendingVerification:
      return StatusChip(text: t.statusPendingVerification, color: ChipColor.amber);
  }
}
