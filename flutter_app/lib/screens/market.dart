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
  static const _crops = ['All', 'Wheat', 'Rice', 'Maize', 'Chilli', 'Cotton'];
  int _seg = 0;
  int _crop = 0;
  int _price = 0;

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
                hintText: 'Search crop, seller or region',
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
              items: const ['Listings', 'Orders', 'Prices'],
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
        return _prices();
    }
  }

  // ───────────────────────────── listings ─────────────────────────────

  Widget _listings() {
    final items = kListings
        .where((l) => _crop == 0 || l.crop == _crops[_crop])
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _crops.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => Choice(
              _crops[i],
              emoji: i == 0 ? null : kCropEmoji[_crops[i]],
              selected: _crop == i,
              onTap: () => setState(() => _crop = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const Panel(
            child: SizedBox(
              height: 80,
              child: Center(
                child: Text('No listings for this crop yet',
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
                            Text('${kOrders[i].crop} · ${num0(kOrders[i].kg)} kg',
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

  // ────────────────────────────── prices ──────────────────────────────

  Widget _prices() {
    final p = kPrices[_price];
    final up = p.change >= 0;
    final tone = up ? Tone.good : Tone.bad;
    return Column(
      children: [
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: kPrices.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => Choice(
              kPrices[i].crop,
              emoji: kPrices[i].emoji,
              selected: _price == i,
              onTap: () => setState(() => _price = i),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('${p.emoji}  ${p.crop}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const Spacer(),
                  Pill('${up ? '+' : ''}${p.change.toStringAsFixed(1)}%',
                      tone: tone,
                      icon: up ? Icons.trending_up_rounded : Icons.trending_down_rounded),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(rupees(p.paise),
                      style: const TextStyle(
                          fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.2)),
                  const SizedBox(width: 6),
                  const Text('/ kg',
                      style: TextStyle(color: C.muted, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomPaint(painter: SparklinePainter(p.series, tone.color)),
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill('median of last 20', tone: Tone.neutral, icon: Icons.functions_rounded),
                  Pill('signed v14', tone: Tone.good, icon: Icons.verified_rounded),
                  Pill('max 3 per pair', tone: Tone.info),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < kPrices.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: C.line),
                _PriceRowTile(
                  row: kPrices[i],
                  selected: i == _price,
                  onTap: () => setState(() => _price = i),
                ),
              ],
            ],
          ),
        ),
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
                        Text(l.crop,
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

class _PriceRowTile extends StatelessWidget {
  final PriceRow row;
  final bool selected;
  final VoidCallback onTap;
  const _PriceRowTile({required this.row, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final up = row.change >= 0;
    final tone = up ? Tone.good : Tone.bad;
    return Tap(
      onTap: onTap,
      child: Container(
        color: selected ? C.cream.withValues(alpha: .7) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(row.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(row.crop,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
            SizedBox(
              width: 70,
              height: 30,
              child: CustomPaint(
                painter: SparklinePainter(row.series, tone.color, fill: false, dot: false),
              ),
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: 76,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(rupees(row.paise),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  Text('${up ? '+' : ''}${row.change.toStringAsFixed(1)}%',
                      style: TextStyle(
                          color: tone.color, fontWeight: FontWeight.w700, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
