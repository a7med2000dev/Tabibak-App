import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import 'app_card.dart';
import 'common_widgets.dart';
import 'status_chip.dart';
import 'status_labels.dart';

class ClinicCard extends StatelessWidget {
  final ClinicDoc clinic;
  final bool availableToday;
  final VoidCallback? onTap;

  const ClinicCard({super.key, required this.clinic, required this.availableToday, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final color = clinic.isFieldPoint ? AppColors.coral : AppColors.teal;
    final bg = clinic.isFieldPoint ? AppColors.coralSoft : AppColors.tealSoft;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                child: Icon(clinic.isFieldPoint ? Icons.festival_outlined : Icons.local_hospital_outlined, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clinic.name, style: AppText.bodyStrong),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        clinic.isFieldPoint
                            ? StatusChip(text: t.typeFieldPoint, color: ChipColor.coral)
                            : StatusChip(text: t.typeClinic, color: ChipColor.teal),
                        if (availableToday) StatusChip(text: t.availableToday, color: ChipColor.green),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MetaText(icon: Icons.location_on_outlined, text: clinic.area),
          const SizedBox(height: 6),
          MetaText(icon: Icons.access_time, text: clinic.workingHours),
          const SizedBox(height: 6),
          Text(t.lastUpdated(agoText(clinic.infoUpdatedAt)), style: AppText.caption.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final DoctorDoc doctor;
  final bool availableToday;
  final String? extra;
  final VoidCallback? onTap;

  const DoctorCard({super.key, required this.doctor, this.availableToday = false, this.extra, this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          AvatarCircle(initials: doctor.initials),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doctor.name, style: AppText.bodyStrong),
                Text('${doctor.specialty} · ${doctor.clinicName}', style: AppText.caption),
                const SizedBox(height: 4),
                MetaText(
                  icon: Icons.calendar_today_outlined,
                  text: extra ?? (availableToday ? t.availableToday : t.noSlotsToday),
                  color: availableToday ? AppColors.success : AppColors.textSecondary,
                ),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_left, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

class ConsultationCard extends StatelessWidget {
  final ConsultationDoc item;
  final bool forDoctor;
  final VoidCallback? onTap;

  const ConsultationCard({super.key, required this.item, this.forDoctor = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.title, style: AppText.bodyStrong)),
              consultationChip(context, item.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(item.symptoms, style: AppText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: MetaText(
                  icon: forDoctor ? Icons.person_outline : Icons.medical_services_outlined,
                  text: forDoctor ? item.patientName : item.doctorName,
                ),
              ),
              const SizedBox(width: 12),
              MetaText(icon: Icons.access_time, text: agoText(item.createdAt)),
            ],
          ),
        ],
      ),
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final AppointmentDoc item;
  final bool forDoctor;
  final VoidCallback? onTap;

  const AppointmentCard({super.key, required this.item, this.forDoctor = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 56,
            decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(12)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${item.start.day}', style: AppText.number.copyWith(color: AppColors.tealDark, height: 1.1)),
                Text(monthName(item.start), style: AppText.caption.copyWith(color: AppColors.tealDark)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(forDoctor ? item.patientName : item.doctorName, style: AppText.bodyStrong),
                Text(forDoctor ? (item.reason.isEmpty ? item.clinicName : item.reason) : item.clinicName, style: AppText.caption),
                const SizedBox(height: 4),
                MetaText(icon: Icons.access_time, text: '${dayName(item.start)} ${timeText(item.start)}'),
              ],
            ),
          ),
          appointmentChip(context, item.status),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(value, style: AppText.number),
          Text(label, style: AppText.caption),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool mine;
  final Color? color;

  const MessageBubble({super.key, required this.text, required this.time, required this.mine, this.color});

  @override
  Widget build(BuildContext context) {
    final bg = color ?? (mine ? AppColors.surface : AppColors.teal);
    final fg = bg == AppColors.teal ? Colors.white : AppColors.textPrimary;
    return Column(
      crossAxisAlignment: mine ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Text(text, style: AppText.body.copyWith(color: fg)),
        ),
        const SizedBox(height: 4),
        Text(time, style: AppText.caption.copyWith(color: AppColors.textTertiary)),
      ],
    );
  }
}

enum FileState { normal, uploading, rejected }

class FileTile extends StatelessWidget {
  final String name;
  final String info;
  final bool image;
  final FileState state;
  final double progress;
  final IconData action;
  final VoidCallback? onAction;

  const FileTile({
    super.key,
    required this.name,
    required this.info,
    this.image = false,
    this.state = FileState.normal,
    this.progress = 0,
    this.action = Icons.delete_outline,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final bad = state == FileState.rejected;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bad ? AppColors.error : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bad ? AppColors.errorSoft : AppColors.infoSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(image ? Icons.image_outlined : Icons.description_outlined, color: bad ? AppColors.error : AppColors.info, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (state == FileState.uploading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: LinearProgressIndicator(
                      value: progress,
                      color: AppColors.teal,
                      backgroundColor: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                Text(info, style: AppText.caption.copyWith(color: bad ? AppColors.error : AppColors.textSecondary)),
              ],
            ),
          ),
          if (onAction != null) IconButton(onPressed: onAction, icon: Icon(action, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

String sizeText(int bytes) {
  final mb = bytes / (1024 * 1024);
  if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
  return '${(bytes / 1024).round()} KB';
}
