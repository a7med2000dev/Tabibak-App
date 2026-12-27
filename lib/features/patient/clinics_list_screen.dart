import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

class ClinicsListScreen extends ConsumerStatefulWidget {
  const ClinicsListScreen({super.key});

  @override
  ConsumerState<ClinicsListScreen> createState() => _ClinicsListScreenState();
}

class _ClinicsListScreenState extends ConsumerState<ClinicsListScreen> {
  int filter = 0;
  String search = '';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final clinics = ref.watch(clinicsProvider);
    final today = ref.watch(clinicsTodayProvider).value ?? <String>{};

    return Scaffold(
      appBar: AppBar(title: Text(t.clinicsTitle), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.patient, index: 1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => search = v.trim()),
            decoration: InputDecoration(hintText: t.searchClinic, prefixIcon: const Icon(Icons.search)),
          ),
          const SizedBox(height: 12),
          FilterChipsRow(
            items: [t.all, t.availableToday, t.filterClinics, t.filterFieldPoints],
            selected: filter,
            onSelected: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 12),
          AsyncView(
            value: clinics,
            onRetry: () => ref.invalidate(clinicsProvider),
            builder: (all) {
              var list = all;
              if (search.isNotEmpty) {
                list = list.where((c) => c.name.contains(search) || c.area.contains(search)).toList();
              }
              if (filter == 1) list = list.where((c) => today.contains(c.id)).toList();
              if (filter == 2) list = list.where((c) => !c.isFieldPoint).toList();
              if (filter == 3) list = list.where((c) => c.isFieldPoint).toList();

              if (list.isEmpty) return EmptyState(icon: Icons.search, title: t.noResults, message: t.noResultsText);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.placesCount(list.length), style: AppText.caption),
                  const SizedBox(height: 8),
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClinicCard(
                        clinic: c,
                        availableToday: today.contains(c.id),
                        onTap: () => context.push(Routes.clinicDetails(c.id)),
                      ),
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
