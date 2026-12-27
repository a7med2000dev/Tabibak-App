import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_chip.dart';

// Opens the clinic location in the phone's maps app (FR-31).
Future<void> openMaps(BuildContext context, ClinicDoc c) async {
  final query = c.lat != null ? '${c.lat},${c.lng}' : Uri.encodeComponent('${c.name} ${c.area}');
  final uri = Uri.parse('geo:0,0?q=$query');
  final web = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
  if (!await launchUrl(uri)) await launchUrl(web, mode: LaunchMode.externalApplication);
}

class ClinicDetailsScreen extends ConsumerWidget {
  final String clinicId;

  const ClinicDetailsScreen({super.key, required this.clinicId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final clinic = ref.watch(clinicProvider(clinicId));
    final doctors = ref.watch(clinicDoctorsProvider(clinicId));
    final today = ref.watch(clinicsTodayProvider).value ?? <String>{};
    final doctorsToday = ref.watch(doctorsTodayProvider).value ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: Text(t.clinicDetailsTitle)),
      body: AsyncView(
        value: clinic,
        builder: (c) {
          if (c == null) return EmptyState(icon: Icons.search, title: t.noResults, message: '');
          final info = [
            [Icons.location_on_outlined, t.address, '${c.address}، ${c.area}'],
            [Icons.access_time, t.workingHours, c.workingHours],
            [Icons.phone_outlined, t.phone, c.phone],
          ];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: c.isFieldPoint ? AppColors.coralSoft : AppColors.tealSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            c.isFieldPoint ? Icons.festival_outlined : Icons.local_hospital_outlined,
                            color: c.isFieldPoint ? AppColors.coral : AppColors.teal,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: AppText.title),
                              const SizedBox(height: 4),
                              Wrap(spacing: 6, runSpacing: 6, children: [
                                c.isFieldPoint
                                    ? StatusChip(text: t.typeFieldPoint, color: ChipColor.coral)
                                    : StatusChip(text: t.typeClinic, color: ChipColor.teal),
                                if (today.contains(c.id)) StatusChip(text: t.availableToday, color: ChipColor.green),
                              ]),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(t.infoUpdatedBy(agoText(c.infoUpdatedAt)), style: AppText.caption.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    for (final row in info)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(row[0] as IconData, color: AppColors.teal, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(row[1] as String, style: AppText.caption),
                                  Text(row[2] as String, style: AppText.bodyStrong),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppButton(text: t.openInMaps, type: ButtonType.secondary, icon: Icons.open_in_new, onPressed: () => openMaps(context, c)),
              const SizedBox(height: 12),
              AsyncView(
                value: doctors,
                builder: (list) => Column(
                  children: [
                    SectionHeader(title: t.clinicDoctors(list.length)),
                    const SizedBox(height: 8),
                    if (list.isEmpty) Text(t.noDoctors, style: AppText.caption),
                    for (final d in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DoctorCard(
                          doctor: d,
                          availableToday: doctorsToday.contains(d.uid),
                          onTap: () => context.push(Routes.doctorProfile(d.uid)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
