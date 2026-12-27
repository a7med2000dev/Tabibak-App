import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum NavRole { patient, doctor, admin }

class AppBottomNav extends StatelessWidget {
  final NavRole role;
  final int index;

  const AppBottomNav({super.key, required this.role, required this.index});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    List<IconData> icons = [];
    List<String> labels = [];
    List<String> routes = [];

    if (role == NavRole.patient) {
      icons = [Icons.home_outlined, Icons.local_hospital_outlined, Icons.history, Icons.notifications_none, Icons.person_outline];
      labels = [t.navHome, t.navClinics, t.navHistory, t.navNotifications, t.navAccount];
      routes = [Routes.patientHome, Routes.clinics, Routes.history, Routes.notifications, Routes.profile];
    } else if (role == NavRole.doctor) {
      icons = [Icons.home_outlined, Icons.list_alt, Icons.calendar_month_outlined, Icons.person_outline];
      labels = [t.navHome, t.navConsultations, t.navSchedule, t.navAccount];
      routes = [Routes.doctorHome, Routes.doctorQueue, Routes.doctorSchedule, Routes.doctorAccount];
    } else {
      icons = [Icons.bar_chart, Icons.local_hospital_outlined, Icons.medical_services_outlined, Icons.calendar_month_outlined, Icons.people_outline];
      labels = [t.navHome, t.navClinic, t.navDoctors, t.navBookings, t.navUsers];
      routes = [Routes.adminHome, Routes.adminClinic, Routes.adminDoctors, Routes.adminBookings, Routes.adminUsers];
    }

    return NavigationBar(
      selectedIndex: index,
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.tealSoft,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(AppText.caption),
      onDestinationSelected: (i) => context.go(routes[i]),
      destinations: [
        for (int i = 0; i < icons.length; i++)
          NavigationDestination(
            icon: Icon(icons[i], color: AppColors.textTertiary),
            selectedIcon: Icon(icons[i], color: AppColors.teal),
            label: labels[i],
          ),
      ],
    );
  }
}
