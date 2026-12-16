import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// User choice when tapping the + Scan Receipt FAB.
enum ScanSourceChoice { camera, gallery, manual }

/// Minimal bottom sheet presenting Camera, Gallery, or Manual Entry.
class ScanSourceSheet extends StatelessWidget {
  const ScanSourceSheet({super.key});

  static Future<ScanSourceChoice?> show(BuildContext context) {
    return showModalBottomSheet<ScanSourceChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ScanSourceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.addReceipt,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.scannedOnDeviceNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _SourceTile(
              icon: Icons.camera_alt_rounded,
              accent: AppColors.emerald,
              title: l10n.takePhoto,
              subtitle: l10n.takePhotoSub,
              onTap: () => Navigator.of(context).pop(ScanSourceChoice.camera),
            ),
            const SizedBox(height: 10),
            _SourceTile(
              icon: Icons.photo_library_rounded,
              accent: const Color(0xFF3B82F6),
              title: l10n.chooseFromGallery,
              subtitle: l10n.chooseFromGallerySub,
              onTap: () => Navigator.of(context).pop(ScanSourceChoice.gallery),
            ),
            const SizedBox(height: 10),
            _SourceTile(
              icon: Icons.edit_note_rounded,
              accent: theme.colorScheme.onSurfaceVariant,
              title: l10n.manualEntry,
              subtitle: l10n.manualEntrySub,
              onTap: () => Navigator.of(context).pop(ScanSourceChoice.manual),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
