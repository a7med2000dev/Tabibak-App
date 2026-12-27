import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';

// FR-17: the admin verifies, activates and suspends the clinic's doctors.
class DoctorsScreen extends ConsumerStatefulWidget {
  const DoctorsScreen({super.key});

  @override
  ConsumerState<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends ConsumerState<DoctorsScreen> {
  int filter = 0;
  String search = '';
  String? busyId;

  Future<void> setStatus(DoctorDoc d, String status, String message) async {
    setState(() => busyId = d.uid);
    try {
      await ref.read(clinicRepoProvider).setUserStatus(d.uid, status);
      if (mounted) showSuccess(context, message);
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final clinicId = ref.watch(adminClinicIdProvider).value;
    final doctors = ref.watch(allDoctorsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.navDoctors), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.admin, index: 2),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.adminAddDoctor),
        icon: const Icon(Icons.add),
        label: Text(t.addDoctor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => search = v.trim()),
            decoration: InputDecoration(hintText: t.searchDoctor, prefixIcon: const Icon(Icons.search)),
          ),
          const SizedBox(height: 12),
          FilterChipsRow(
            items: [t.all, t.statusPendingVerification, t.statusActive, t.statusSuspended],
            selected: filter,
            onSelected: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 12),
          AsyncView(
            value: doctors,
            builder: (all) {
              var list = all.where((d) => d.clinicId == clinicId).toList();
              if (filter == 1) list = list.where((d) => d.accountStatus == AccountStatus.pendingVerification).toList();
              if (filter == 2) list = list.where((d) => d.accountStatus == AccountStatus.active).toList();
              if (filter == 3) list = list.where((d) => d.accountStatus == AccountStatus.suspended).toList();
              if (search.isNotEmpty) list = list.where((d) => d.name.contains(search) || d.specialty.contains(search)).toList();
              if (list.isEmpty) return EmptyState(icon: Icons.search, title: t.noResults, message: '');
              return Column(
                children: [
                  for (final d in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                AvatarCircle(initials: d.initials, size: 44),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(d.name, style: AppText.bodyStrong),
                                      Text('${d.specialty}${d.license.isEmpty ? '' : ' · ${d.license}'}', style: AppText.caption),
                                    ],
                                  ),
                                ),
                                accountChip(context, d.accountStatus),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _actions(context, d),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 60),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, DoctorDoc d) {
    final t = context.t;
    final busy = busyId == d.uid;
    if (d.accountStatus == AccountStatus.pendingVerification) {
      return AppButton(text: t.verifyActivate, loading: busy, onPressed: () => setStatus(d, 'active', t.doctorActivated));
    }
    if (d.accountStatus == AccountStatus.active) {
      return AppButton(text: t.suspend, type: ButtonType.danger, loading: busy, onPressed: () => setStatus(d, 'suspended', t.doctorSuspended));
    }
    return AppButton(text: t.reactivate, type: ButtonType.secondary, loading: busy, onPressed: () => setStatus(d, 'active', t.doctorActivated));
  }
}
