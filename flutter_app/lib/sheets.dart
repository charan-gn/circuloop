import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> showRegisterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: const _RegisterBody(),
    ),
  );
}

Future<void> showQrSheet(BuildContext context, Lot b) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _SheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${b.emoji}  ${b.material} · ${num0(b.kg)} kg',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Buyers scan this to verify the full chain',
              style: TextStyle(color: C.muted.withValues(alpha: .9), fontSize: 13.5)),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: C.cream,
              borderRadius: BorderRadius.circular(28),
            ),
            child: QrImageView(
              data: 'circuloop://lot/${b.id}',
              size: 210,
              backgroundColor: Colors.transparent,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.circle, color: C.forest),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.circle,
                color: C.forest,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('circuloop://lot/${b.shortId}', style: mono(12.5)),
          const SizedBox(height: 20),
          PrimaryButton('Done', onTap: () => Navigator.of(ctx).pop()),
        ],
      ),
    ),
  );
}

class _SheetFrame extends StatelessWidget {
  final Widget child;
  const _SheetFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          22, 12, 22, 22 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: C.line,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _RegisterBody extends StatefulWidget {
  const _RegisterBody();

  @override
  State<_RegisterBody> createState() => _RegisterBodyState();
}

class _RegisterBodyState extends State<_RegisterBody> {
  static const materials = ['PET', 'Cardboard', 'Metal', 'E-waste', 'Cooking oil'];
  int _material = 0;
  int _grade = 0;
  final _kg = TextEditingController(text: '1000');

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Register lot',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -.5)),
          const SizedBox(height: 4),
          const Text('Signed on this phone, even with no signal.',
              style: TextStyle(color: C.muted, fontSize: 14)),
          const SizedBox(height: 20),
          const Text('Material', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < materials.length; i++)
                Choice(materials[i],
                    emoji: kMaterialEmoji[materials[i]],
                    selected: _material == i,
                    onTap: () => setState(() => _material = i)),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Quantity', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 10),
          TextField(
            controller: _kg,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            decoration: InputDecoration(
              filled: true,
              fillColor: C.cream,
              suffixText: 'kg',
              prefixIcon: const Icon(Icons.scale_rounded, color: C.moss),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Grade', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 10),
          Segmented(
            items: const ['A', 'B', 'C'],
            index: _grade,
            onChanged: (i) => setState(() => _grade = i),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            'Sign & queue',
            icon: Icons.draw_rounded,
            onTap: () {
              toast(context, 'LOT_CREATE signed · queued for relay');
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
