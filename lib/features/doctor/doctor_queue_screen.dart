import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

// FR-25: the doctor's consultation queue, oldest first.
class DoctorQueueScreen extends ConsumerStatefulWidget {
  const DoctorQueueScreen({super.key});

  @override
  ConsumerState<DoctorQueueScreen> createState() => _DoctorQueueScreenState();
}

class _DoctorQueueScreenState extends ConsumerState<DoctorQueueScreen> {
  int filter = 0;
  String search = '';

  static const _filters = [
    [ConsultationStatus.submitted],
    [ConsultationStatus.underReview],
    [ConsultationStatus.waitingForPatient],
    [ConsultationStatus.answered, ConsultationStatus.appointmentRecommended],
    [ConsultationStatus.closed],
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final consultations = ref.watch(doctorConsultationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.navConsultations), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.doctor, index: 1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => search = v.trim()),
            decoration: InputDecoration(hintText: t.searchPatient, prefixIcon: const Icon(Icons.search)),
          ),
          const SizedBox(height: 12),
          FilterChipsRow(
            items: [t.statusSubmitted, t.statusUnderReview, t.statusWaitingForPatient, t.statusAnswered, t.statusClosed],
            selected: filter,
            onSelected: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 8),
          MetaText(icon: Icons.sort, text: t.sortOldest),
          const SizedBox(height: 12),
          AsyncView(
            value: consultations,
            builder: (all) {
              var list = all.where((c) => _filters[filter].contains(c.status)).toList();
              if (search.isNotEmpty) {
                list = list.where((c) => c.patientName.contains(search) || c.title.contains(search)).toList();
              }
              if (list.isEmpty) return EmptyState(icon: Icons.inbox_outlined, title: t.noResults, message: t.nothingToReview);
              return Column(
                children: [
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ConsultationCard(item: c, forDoctor: true, onTap: () => context.push(Routes.doctorReview(c.id))),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
