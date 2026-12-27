class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const recovery = '/recovery';
  static const limits = '/limits';
  static const pending = '/pending';
  static const suspended = '/suspended';
  static const changePassword = '/account/password';

  static const patientHome = '/patient';
  static const clinics = '/patient/clinics';
  static const history = '/patient/history';
  static const notifications = '/patient/notifications';
  static const profile = '/patient/profile';
  static const editProfile = '/patient/edit-profile';
  static const assistant = '/patient/assistant';
  static const newConsultationBase = '/patient/new-consultation';

  static String clinicDetails(String id) => '/patient/clinic/$id';
  static String doctorProfile(String id, {String? consultationId}) =>
      '/patient/doctor/$id${consultationId == null ? '' : '?c=$consultationId'}';
  static String booking(String slotId, {String? consultationId}) =>
      '/patient/booking/$slotId${consultationId == null ? '' : '?c=$consultationId'}';
  static String bookingDone(String id) => '/patient/booking-done/$id';
  static String newConsultation({String? doctorId}) =>
      '$newConsultationBase${doctorId == null ? '' : '?doctor=$doctorId'}';
  static String consultation(String id) => '/patient/consultation/$id';
  static String appointment(String id) => '/patient/appointment/$id';

  static const doctorHome = '/doctor';
  static const doctorQueue = '/doctor/queue';
  static const doctorSchedule = '/doctor/schedule';
  static const doctorAccount = '/doctor/profile';
  static String doctorReview(String id) => '/doctor/review/$id';

  static const adminHome = '/admin';
  static const adminClinic = '/admin/clinic';
  static const adminDoctors = '/admin/doctors';
  static const adminAddDoctor = '/admin/add-doctor';
  static const adminSchedule = '/admin/schedule';
  static const adminBookings = '/admin/bookings';
  static const adminUsers = '/admin/users';
}
