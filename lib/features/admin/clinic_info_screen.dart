import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

// FR-31: the admin keeps the clinic's type, location, area and hours up to date.
class ClinicInfoScreen extends ConsumerWidget {
  const ClinicInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final clinicId = ref.watch(adminClinicIdProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.clinicInfoTitle), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.admin, index: 1),
      body: AsyncView(
        value: clinicId,
        builder: (id) {
          if (id == null) return EmptyState(icon: Icons.local_hospital_outlined, title: t.noClinicLinked, message: '');
          return AsyncView(
            value: ref.watch(clinicProvider(id)),
            builder: (c) => c == null ? const ErrorBox() : _ClinicForm(clinic: c),
          );
        },
      ),
    );
  }
}

class _ClinicForm extends ConsumerStatefulWidget {
  final ClinicDoc clinic;

  const _ClinicForm({required this.clinic});

  @override
  ConsumerState<_ClinicForm> createState() => _ClinicFormState();
}

class _ClinicFormState extends ConsumerState<_ClinicForm> {
  final formKey = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.clinic.name);
  late final area = TextEditingController(text: widget.clinic.area);
  late final address = TextEditingController(text: widget.clinic.address);
  late final hours = TextEditingController(text: widget.clinic.workingHours);
  late final phone = TextEditingController(text: widget.clinic.phone);
  late final lat = TextEditingController(text: widget.clinic.lat?.toString() ?? '');
  late final lng = TextEditingController(text: widget.clinic.lng?.toString() ?? '');
  late int type = widget.clinic.isFieldPoint ? 1 : 0;
  bool saving = false;

  Future<void> save() async {
    final t = context.t;
    if (!formKey.currentState!.validate()) return;
    final la = double.tryParse(lat.text.trim());
    final lo = double.tryParse(lng.text.trim());
    setState(() => saving = true);
    try {
      await ref.read(clinicRepoProvider).updateClinic(widget.clinic.id, {
        'name': name.text.trim(),
        'clinicType': type == 1 ? 'field_medical_point' : 'clinic',
        'area': area.text.trim(),
        'address': address.text.trim(),
        'workingHours': hours.text.trim(),
        'phone': phone.text.trim(),
        if (la != null && lo != null) 'location': GeoPoint(la, lo),
      });
      if (mounted) showSuccess(context, t.changesSaved);
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [name, area, address, hours, phone, lat, lng]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    String? coord(String? v) => (v == null || v.isEmpty || double.tryParse(v) != null) ? null : t.invalidNumber;

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NoticeBox(type: NoticeType.info, message: '${t.clinicInfoNotice}\n${t.lastUpdated(agoText(widget.clinic.infoUpdatedAt))}'),
          const SizedBox(height: 16),
          AppTextField(label: t.clinicName, controller: name, validator: (v) => validateRequired(context, v)),
          const SizedBox(height: 16),
          Text(t.placeType, style: AppText.label),
          const SizedBox(height: 6),
          SegmentTabs(items: [t.typeClinic, t.typeFieldPoint], selected: type, onChanged: (i) => setState(() => type = i)),
          const SizedBox(height: 16),
          AppTextField(label: t.area, controller: area, hint: t.areaHint, validator: (v) => validateRequired(context, v)),
          const SizedBox(height: 16),
          AppTextField(label: t.detailedAddress, controller: address),
          const SizedBox(height: 16),
          Text(t.mapLocation, style: AppText.label),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: AppTextField(label: '', hint: t.latitude, controller: lat, ltr: true, keyboard: TextInputType.number, validator: coord)),
              const SizedBox(width: 8),
              Expanded(child: AppTextField(label: '', hint: t.longitude, controller: lng, ltr: true, keyboard: TextInputType.number, validator: coord)),
            ],
          ),
          const SizedBox(height: 4),
          Text(t.pickLocation, style: AppText.caption.copyWith(color: AppColors.textTertiary)),
          const SizedBox(height: 16),
          AppTextField(label: t.workingHours, controller: hours, hint: t.hoursHint, validator: (v) => validateRequired(context, v)),
          const SizedBox(height: 16),
          AppTextField(label: t.clinicPhone, controller: phone, ltr: true, keyboard: TextInputType.phone),
          const SizedBox(height: 16),
          AppButton(text: t.saveAndPublish, loading: saving, onPressed: save),
        ],
      ),
    );
  }
}
