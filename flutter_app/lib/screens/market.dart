import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const _materials = ['All', 'PET', 'Cardboard', 'Metal', 'E-waste', 'Cooking oil'];
  int _seg = 0;
  int _material = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          const Reveal(
            index: 0,
            child: Row(
              children: [
                Expanded(
                  child: Text('Market',
                      style: TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.8)),
                ),
                RoundIconButton(Icons.tune_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Reveal(
            index: 1,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search material, seller or area',
                hintStyle: const TextStyle(color: C.muted, fontWeight: FontWeight.w600),
                prefixIcon: const Icon(Icons.search_rounded, color: C.muted),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: C.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: C.forest, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Reveal(
            index: 2,
            child: Segmented(
              items: const ['Listings', 'Orders'],
              index: _seg,
              onChanged: (i) => setState(() => _seg = i),
            ),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: KeyedSubtree(key: ValueKey(_seg), child: _body()),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    switch (_seg) {
      case 0:
        return _listings();
      case 1:
        return _orders();
      default:
        return _orders();
    }
  }

  // ───────────────────────────── listings ─────────────────────────────

  Widget _listings() {
    final items = kListings
        .where((l) => _material == 0 || l.material == _materials[_material])
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _materials.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => Choice(
              _materials[i],
              emoji: i == 0 ? null : kMaterialEmoji[_materials[i]],
              selected: _material == i,
              onTap: () => setState(() => _material = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const Panel(
            child: SizedBox(
              height: 80,
              child: Center(
                child: Text('No listings for this material yet',
                    style: TextStyle(color: C.muted, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        for (var i = 0; i < items.length; i++) ...[
          Reveal(index: i, child: _ListingCard(items[i])),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  // ────────────────────────────── orders ──────────────────────────────

  Widget _orders() {
    return Column(
      children: [
        for (var i = 0; i < kOrders.length; i++) ...[
          Reveal(
            index: i,
            child: Panel(
              child: Column(
                children: [
                  Row(
                    children: [
                      EmojiBox(kOrders[i].emoji, size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${kOrders[i].material} · ${num0(kOrders[i].kg)} kg',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(kOrders[i].party,
                                style: const TextStyle(color: C.muted, fontSize: 13)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(rupees(kOrders[i].paise * kOrders[i].kg),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text('${rupees(kOrders[i].paise)}/kg',
                              style: const TextStyle(color: C.muted, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Steps(
                    labels: const ['Placed', 'Accepted', 'Delivered'],
                    step: kOrders[i].step,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ListingCard extends StatelessWidget {
  final Listing l;
  const _ListingCard(this.l);

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              EmojiBox(l.emoji),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(l.material,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                        const SizedBox(width: 8),
                        Pill('Grade ${l.grade}', tone: l.grade == 'A' ? Tone.good : Tone.warn),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text('${l.seller} · ${l.region}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: C.muted, fontSize: 13)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(rupees(l.paise),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  const Text('per kg', style: TextStyle(color: C.muted, fontSize: 11.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.scale_rounded, size: 17, color: C.moss),
              const SizedBox(width: 6),
              Expanded(
                child: Text('${num0(l.kg)} kg available',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              ),
              Tap(
                onTap: () => toast(context, 'ORDER signed · queued (142 B)'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: BoxDecoration(
                    color: C.forest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Order',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, color: C.lime, size: 17),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
