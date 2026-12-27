// Status values used across the app. Firestore stores them as text
// (see models.dart for the conversion).

enum ConsultationStatus { submitted, underReview, waitingForPatient, answered, appointmentRecommended, closed }

enum AppointmentStatus { pending, confirmed, cancelled, completed, noShow }

enum AccountStatus { active, suspended, pendingVerification }
