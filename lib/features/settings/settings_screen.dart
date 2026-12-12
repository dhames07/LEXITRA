import 'package:flutter/material.dart';

import '../../core/models/progress.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.progress, required this.onProgressUpdated});
  final ProgressData progress;
  final Future<void> Function(ProgressData) onProgressUpdated;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ProgressData _progress = widget.progress;

  Future<void> _change(ProgressData next) async {
    setState(() => _progress = next);
    await widget.onProgressUpdated(next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800))),
    body: ListView(padding: const EdgeInsets.all(20), children: <Widget>[
      _SettingTile(icon: Icons.dark_mode_rounded, title: 'Dark appearance', subtitle: 'A comfortable low-light look', trailing: Switch(value: _progress.darkMode, onChanged: (bool value) => _change(_progress.copyWith(darkMode: value)))),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        const Text('Privacy at a glance', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 7),
        Text('LEXITRA works offline. Game progress is stored on this device. This build does not include analytics, advertising SDKs, account registration, location access or remote AI calls.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12, height: 1.5)),
      ])),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: LexitraPalette.violet.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(17)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text('LEXITRA · Build 1.0.0', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
        SizedBox(height: 5),
        Text('An original word adventure. Made to play offline.', style: TextStyle(fontSize: 11)),
      ])),
    ]),
  );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.subtitle, required this.trailing});
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17)), child: Row(children: <Widget>[
    Container(width: 40, height: 40, decoration: BoxDecoration(color: LexitraPalette.violet.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: LexitraPalette.violetBright)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      Text(subtitle, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
    ])),
    trailing,
  ]));
}
