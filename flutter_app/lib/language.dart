import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n.dart';
import 'theme.dart';
import 'widgets.dart';

/// Big, icon-first language picker. [first] = welcome screen (no back button).
class LanguageScreen extends StatelessWidget {
  final bool first;
  const LanguageScreen({super.key, this.first = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!first)
                Tap(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Icon(Icons.arrow_back_rounded, size: 28),
                  ),
                ),
              const Text('🌐', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 12),
              const Text('Choose your language',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              const SizedBox(height: 4),
              const Text('अपनी भाषा चुनें  ·  మీ భాషను ఎంచుకోండి',
                  style: TextStyle(fontSize: 15, color: C.muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 28),
              for (final l in Lang.values) ...[
                _LangCard(l, selected: appLang.value == l, onTap: () {
                  HapticFeedback.mediumImpact();
                  appLang.value = l;
                  if (!first && Navigator.of(context).canPop()) Navigator.of(context).pop();
                }),
                const SizedBox(height: 14),
              ],
              const Spacer(),
              Center(
                child: Text(tr('change_later'),
                    style: const TextStyle(color: C.muted, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  final Lang lang;
  final bool selected;
  final VoidCallback onTap;
  const _LangCard(this.lang, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
        decoration: BoxDecoration(
          color: selected ? C.forest : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: selected ? C.forest : C.line, width: 1.5),
        ),
        child: Row(
          children: [
            Text(lang.flag, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(lang.native,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : C.ink)),
            ),
            Icon(selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                size: 30, color: selected ? C.lime : C.muted),
          ],
        ),
      ),
    );
  }
}
