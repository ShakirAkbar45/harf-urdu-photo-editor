import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/phrases.dart';
import '../models/canvas_background.dart';
import '../services/settings_controller.dart';
import '../theme.dart';
import 'editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.settings});

  final SettingsController settings;

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    try {
      // On Android 13+ this uses the system Photo Picker, so the app
      // never needs broad storage permission.
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2400,
        imageQuality: 92,
      );
      if (file == null || !context.mounted) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      _openEditor(context, CanvasBackground.photo(bytes));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open that photo. Try another one.'),
        ),
      );
    }
  }

  void _openEditor(
    BuildContext context,
    CanvasBackground background, {
    String? starterText,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          initialBackground: background,
          starterText: starterText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const _Logo(),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(settings: settings),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: [
                _HeroCard(
                  onPick: () => _pickPhoto(context, ImageSource.gallery),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.photo_camera_outlined,
                        title: 'Camera',
                        subtitle: 'Take a new photo',
                        onTap: () => _pickPhoto(context, ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.gradient_rounded,
                        title: 'Plain design',
                        subtitle: 'Text on a colour',
                        onTap: () => _openEditor(
                          context,
                          CanvasBackground.gradient(gradientPresets.first),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Start from a template',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 168,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: starterTemplates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final t = starterTemplates[i];
                  return _TemplateCard(
                    template: t,
                    onTap: () => _openEditor(
                      context,
                      CanvasBackground.gradient(
                        gradientPresets[t.gradientIndex],
                      ),
                      starterText: t.text,
                    ),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            sliver: SliverList.list(
              children: [
                Text('Made for Urdu', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in const [
                      (Icons.font_download_outlined, '4 Urdu fonts'),
                      (Icons.format_textdirection_r_to_l, 'Right-to-left'),
                      (Icons.dark_mode_outlined, 'Dark mode'),
                      (Icons.wifi_off_rounded, 'Works offline'),
                      (Icons.block_rounded, 'No ads'),
                      (Icons.hd_outlined, 'HD export'),
                    ])
                      Chip(
                        avatar: Icon(f.$1, size: 18, color: scheme.primary),
                        label: Text(f.$2),
                        side: BorderSide.none,
                        backgroundColor: scheme.surfaceContainer,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Harf'),
        const SizedBox(width: 10),
        Text(
          'حرف',
          style: TextStyle(
            fontFamily: 'NotoNastaliqUrdu',
            fontSize: 22,
            height: 1.4,
            color: scheme.primary,
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onPick});
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B7A5E), Color(0xFF053B2E)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'اپنی تصویر پر اردو لکھیں',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'NotoNastaliqUrdu',
              fontSize: 28,
              height: 2.0,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Write beautiful Urdu on your photos in seconds.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose a photo'),
              style: FilledButton.styleFrom(
                backgroundColor: brandGold,
                foregroundColor: const Color(0xFF2B1D00),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(height: 14),
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});
  final StarterTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = gradientPresets[template.gradientIndex];
    final textColor = colors.first.computeLuminance() > 0.6
        ? const Color(0xFF3B2A12)
        : Colors.white;
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              height: 132,
              width: 132,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
              ),
              child: InkWell(
                onTap: onTap,
                child: Center(
                  child: Text(
                    template.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'NotoNastaliqUrdu',
                      fontSize: template.text.contains('\n') ? 13 : 18,
                      height: 1.9,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(template.title, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}
