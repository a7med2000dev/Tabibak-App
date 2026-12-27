import 'package:go_router/go_router.dart';

import '../../features/admin/add_doctor_screen.dart';
import '../../features/admin/admin_home_screen.dart';
import '../../features/admin/bookings_screen.dart';
import '../../features/admin/clinic_info_screen.dart';
import '../../features/admin/doctors_screen.dart';
import '../../features/admin/schedule_management_screen.dart';
import '../../features/admin/users_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/password_recovery_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/service_limits_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/common/state_screens.dart';
import '../../features/doctor/doctor_account_screen.dart';
import '../../features/doctor/doctor_home_screen.dart';
import '../../features/doctor/doctor_queue_screen.dart';
import '../../features/doctor/doctor_review_screen.dart';
import '../../features/doctor/doctor_schedule_screen.dart';
import '../../features/patient/ai_assistant_screen.dart';
import '../../features/patient/appointment_details_screen.dart';
import '../../features/patient/booking_done_screen.dart';
import '../../features/patient/booking_screen.dart';
import '../../features/patient/change_password_screen.dart';
import '../../features/patient/clinic_details_screen.dart';
import '../../features/patient/clinics_list_screen.dart';
import '../../features/patient/consultation_details_screen.dart';
import '../../features/patient/doctor_profile_screen.dart';
import '../../features/patient/edit_profile_screen.dart';
import '../../features/patient/history_screen.dart';
import '../../features/patient/new_consultation_screen.dart';
import '../../features/patient/notifications_screen.dart';
import '../../features/patient/patient_home_screen.dart';
import '../../features/patient/patient_profile_screen.dart';
import '../session.dart';
import 'routes.dart';

const _publicRoutes = [Routes.onboarding, Routes.login, Routes.register, Routes.recovery, Routes.limits];

String homeOf(String role) {
  if (role == 'doctor') return Routes.doctorHome;
  if (role == 'admin') return Routes.adminHome;
  return Routes.patientHome;
}

GoRouter createRouter(Session session) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: session,
    // Role-based access (FR-27): each role only opens its own screens.
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isPublic = _publicRoutes.contains(loc);

      if (session.loading) return loc == Routes.splash ? null : Routes.splash;

      if (session.user == null) {
        if (isPublic) return null;
        return session.seenOnboarding ? Routes.login : Routes.onboarding;
      }

      final profile = session.profile;
      if (profile == null) return loc == Routes.splash ? null : Routes.splash;

      if (profile.status == 'suspended') return loc == Routes.suspended ? null : Routes.suspended;
      if (profile.status == 'pending_verification') return loc == Routes.pending ? null : Routes.pending;

      final home = homeOf(profile.role);
      if (loc == Routes.changePassword || loc == Routes.limits) return null;
      if (isPublic || loc == Routes.splash || loc == Routes.pending || loc == Routes.suspended) return home;
      if (!loc.startsWith(home)) return home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (c, s) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: Routes.limits, builder: (c, s) => const ServiceLimitsScreen()),
      GoRoute(path: Routes.login, builder: (c, s) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (c, s) => const RegisterScreen()),
      GoRoute(path: Routes.recovery, builder: (c, s) => const PasswordRecoveryScreen()),
      GoRoute(path: Routes.pending, builder: (c, s) => const PendingAccountScreen()),
      GoRoute(path: Routes.suspended, builder: (c, s) => const SuspendedAccountScreen()),
      GoRoute(path: Routes.changePassword, builder: (c, s) => const ChangePasswordScreen()),

      GoRoute(path: Routes.patientHome, builder: (c, s) => const PatientHomeScreen()),
      GoRoute(path: Routes.clinics, builder: (c, s) => const ClinicsListScreen()),
      GoRoute(path: '/patient/clinic/:id', builder: (c, s) => ClinicDetailsScreen(clinicId: s.pathParameters['id']!)),
      GoRoute(
        path: '/patient/doctor/:id',
        builder: (c, s) => DoctorProfileScreen(doctorId: s.pathParameters['id']!, consultationId: s.uri.queryParameters['c']),
      ),
      GoRoute(
        path: '/patient/booking/:slotId',
        builder: (c, s) => BookingScreen(slotId: s.pathParameters['slotId']!, consultationId: s.uri.queryParameters['c']),
      ),
      GoRoute(path: '/patient/booking-done/:id', builder: (c, s) => BookingDoneScreen(appointmentId: s.pathParameters['id']!)),
      GoRoute(
        path: Routes.newConsultationBase,
        builder: (c, s) => NewConsultationScreen(doctorId: s.uri.queryParameters['doctor']),
      ),
      GoRoute(path: '/patient/consultation/:id', builder: (c, s) => ConsultationDetailsScreen(consultationId: s.pathParameters['id']!)),
      GoRoute(path: Routes.history, builder: (c, s) => const HistoryScreen()),
      GoRoute(path: '/patient/appointment/:id', builder: (c, s) => AppointmentDetailsScreen(appointmentId: s.pathParameters['id']!)),
      GoRoute(path: Routes.notifications, builder: (c, s) => const NotificationsScreen()),
      GoRoute(path: Routes.profile, builder: (c, s) => const PatientProfileScreen()),
      GoRoute(path: Routes.editProfile, builder: (c, s) => const EditProfileScreen()),
      GoRoute(path: Routes.assistant, builder: (c, s) => const AiAssistantScreen()),

      GoRoute(path: Routes.doctorHome, builder: (c, s) => const DoctorHomeScreen()),
      GoRoute(path: Routes.doctorQueue, builder: (c, s) => const DoctorQueueScreen()),
      GoRoute(path: '/doctor/review/:id', builder: (c, s) => DoctorReviewScreen(consultationId: s.pathParameters['id']!)),
      GoRoute(path: Routes.doctorSchedule, builder: (c, s) => const DoctorScheduleScreen()),
      GoRoute(path: Routes.doctorAccount, builder: (c, s) => const DoctorAccountScreen()),

      GoRoute(path: Routes.adminHome, builder: (c, s) => const AdminHomeScreen()),
      GoRoute(path: Routes.adminClinic, builder: (c, s) => const ClinicInfoScreen()),
      GoRoute(path: Routes.adminDoctors, builder: (c, s) => const DoctorsScreen()),
      GoRoute(path: Routes.adminAddDoctor, builder: (c, s) => const AddDoctorScreen()),
      GoRoute(path: Routes.adminSchedule, builder: (c, s) => const ScheduleManagementScreen()),
      GoRoute(path: Routes.adminBookings, builder: (c, s) => const BookingsScreen()),
      GoRoute(path: Routes.adminUsers, builder: (c, s) => const UsersScreen()),
    ],
  );
}
