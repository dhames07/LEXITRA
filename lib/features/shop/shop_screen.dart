import 'package:flutter/material.dart';

import '../../core/models/progress.dart';
import '../../core/theme/app_theme.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.progress, required this.onProgressUpdated});
  final ProgressData progress;
  final Future<void> Function(ProgressData) onProgressUpdated;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late ProgressData _progress = widget.progress;
  bool _busy = false;

  Future<void> _buyHints() async {
    if (_busy) return;
    const int price = 90;
    if (_progress.coins < price) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You need 90 coins for this pack.')));
      return;
    }
    setState(() => _busy = true);
    final ProgressData next = _progress.copyWith(coins: _progress.coins - price, hintInventory: _progress.hintInventory + 3);
    await widget.onProgressUpdated(next);
    if (!mounted) return;
    setState(() { _progress = next; _busy = false; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Three hints added to your inventory.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tool shop', style: TextStyle(fontWeight: FontWeight.w800)), actions: <Widget>[
      Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Row(children: <Widget>[const Icon(Icons.monetization_on_rounded, color: LexitraPalette.gold, size: 17), const SizedBox(width: 5), Text('${_progress.coins}', style: const TextStyle(fontWeight: FontWeight.w900))]))),
    ]),
    body: ListView(padding: const EdgeInsets.all(20), children: <Widget>[
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: <Color>[Color(0xFF443B94), Color(0xFF7763D6)]), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        const Icon(Icons.backpack_rounded, size: 34, color: LexitraPalette.gold),
        const SizedBox(height: 11),
        const Text('Your puzzle toolkit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 21)),
        const SizedBox(height: 5),
        Text('${_progress.hintInventory} hint${_progress.hintInventory == 1 ? '' : 's'} available', style: const TextStyle(color: Color(0xFFE2DCFF), fontSize: 12)),
      ])),
      const SizedBox(height: 17),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)), child: Row(children: <Widget>[
        Container(width: 51, height: 51, decoration: BoxDecoration(color: LexitraPalette.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.lightbulb_rounded, color: LexitraPalette.gold, size: 28)),
        const SizedBox(width: 13),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Clue pack', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          SizedBox(height: 4),
          Text('3 hints · reveal a word when you are stuck', style: TextStyle(fontSize: 11)),
        ])),
        Column(children: <Widget>[
          const Text('90 coins', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
          const SizedBox(height: 5),
          FilledButton(onPressed: _busy ? null : _buyHints, child: Text(_busy ? '...' : 'Get pack')),
        ]),
      ])),
      const SizedBox(height: 13),
      Text('Earn coins by finishing puzzles, completing the daily challenge and unlocking achievements. There are no real-money purchases in this build.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12, height: 1.5)),
    ]),
  );
}
