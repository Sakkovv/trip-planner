import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../core/storage/settings_notifier.dart';
import '../auth/auth_notifier.dart';
import '../auth/login_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickPhoto(BuildContext context) async {
    final status = await Permission.photos.request();
    if (!context.mounted) return;
    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(context);
      return;
    }
    if (!status.isGranted && !status.isLimited) return;

    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !context.mounted) return;

    final docsDir = await getApplicationDocumentsDirectory();
    final savedPath = '${docsDir.path}/profile_avatar.jpg';
    await File(picked.path).copy(savedPath);
    if (context.mounted) {
      await context.read<SettingsNotifier>().setAvatarPath(savedPath);
    }
  }

  Future<void> _showSettingsDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Нужен доступ к галерее'),
        content: const Text('Разрешите доступ к фото в настройках приложения.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Настройки'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDebugHost(
    BuildContext context,
    SettingsNotifier settings,
  ) async {
    final ctrl = TextEditingController(text: settings.debugHostOverride ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer: API host'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'example.invalid'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await settings.setDebugHostOverride(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final avatar = settings.avatarPath;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: GestureDetector(
            onTap: () => _pickPhoto(context),
            child: CircleAvatar(
              radius: 40,
              backgroundImage: (avatar != null && File(avatar).existsSync())
                  ? FileImage(File(avatar))
                  : null,
              child: avatar == null
                  ? const Icon(Icons.camera_alt, size: 32)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Dark Mode'),
          value: settings.isDarkMode,
          onChanged: (v) => context.read<SettingsNotifier>().setDarkMode(v),
        ),
        ListTile(
          title: const Text('About'),
          trailing: const Icon(Icons.info_outline),
          onTap: () => Navigator.of(context).pushNamed(AboutScreen.routeName),
        ),
        if (kDebugMode)
          ListTile(
            title: const Text('Developer: API host'),
            subtitle: Text(settings.debugHostOverride ?? 'Default (Env)'),
            onTap: () => _editDebugHost(context, settings),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await context.read<AuthNotifier>().logout();
            if (context.mounted) {
              await Navigator.of(
                context,
              ).pushReplacementNamed(LoginScreen.routeName);
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out'),
        ),
      ],
    );
  }
}
