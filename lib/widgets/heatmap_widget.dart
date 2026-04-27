import 'package:flutter/material.dart';
import '../logic/card_logic.dart';

class HeatmapWidget extends StatelessWidget {
  final int corteDay;
  final int pagoDay;
  const HeatmapWidget({super.key, required this.corteDay, required this.pagoDay});

  @override
  Widget build(BuildContext context) {
    final hm     = CardLogic.computeHeatmap(corteDay, pagoDay);
    final maxD   = hm.map((h) => h.days).reduce((a, b) => a > b ? a : b);
    final minD   = hm.map((h) => h.days).reduce((a, b) => a < b ? a : b);
    final range  = (maxD - minD).toDouble().clamp(1, double.infinity);
    final today  = DateTime.now().day;

    // Top 3
    final sorted = [...hm]..sort((a, b) => b.days.compareTo(a.days));
    final top3   = <HeatmapDay>[];
    final seen   = <int>{};
    for (final h in sorted) {
      if (!seen.contains(h.days)) { top3.add(h); seen.add(h.days); }
      if (top3.length == 3) break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MEJORES DÍAS PARA COMPRAR',
          style: TextStyle(
              color: Color(0xFF7B7F9E), fontSize: 10, letterSpacing: .7),
        ),
        const SizedBox(height: 12),

        // Barras
        SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: hm.map((h) {
              final ratio = (h.days - minD) / range;
              final color = _heatColor(ratio);
              final barH  = 8 + ratio * 40;
              final isToday = h.day == today;
              final isCut   = h.day == corteDay;
              final isPago  = h.day == pagoDay;
              final isBest  = h.days == maxD;

              return Expanded(
                child: Tooltip(
                  message: 'Día ${h.day}: ${h.days}d${isCut ? ' ✂' : ''}${isPago ? ' 💳' : ''}${isToday ? ' ← hoy' : ''}',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                        height: barH,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFF6C63FF)
                              : color.withOpacity(.8),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3)),
                          border: isBest
                              ? Border.all(
                                  color: const Color(0xFFFFD200).withOpacity(.6),
                                  width: 1)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${h.day}',
                        style: TextStyle(
                          fontSize: 7,
                          color: isToday
                              ? const Color(0xFF6C63FF)
                              : isCut
                                  ? const Color(0xFFFF6584)
                                  : isPago
                                      ? const Color(0xFF43E97B)
                                      : isBest
                                          ? const Color(0xFFFFD200)
                                          : const Color(0xFF7B7F9E),
                          fontWeight: (isToday || isCut || isPago || isBest)
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 10),

        // Leyenda
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _Leg(color: const Color(0xFF43E97B), label: 'Óptimo (${maxD}d)'),
            _Leg(color: const Color(0xFFFFD200), label: 'Medio'),
            _Leg(color: const Color(0xFFFF6584), label: 'Mínimo (${minD}d)'),
            _Leg(color: const Color(0xFF6C63FF), label: 'Hoy'),
          ],
        ),

        const SizedBox(height: 12),

        // Top 3
        Row(
          children: [
            for (int i = 0; i < top3.length; i++) ...[
              Expanded(child: _RankCard(medal: _medals[i], day: top3[i])),
              if (i < top3.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}

const _medals = ['🥇', '🥈', '🥉'];

Color _heatColor(double r) {
  if (r >= .8) return const Color(0xFF43E97B);
  if (r >= .6) return const Color(0xFF7ED957);
  if (r >= .4) return const Color(0xFFFFD200);
  if (r >= .2) return const Color(0xFFF7971E);
  return const Color(0xFFFF6584);
}

class _Leg extends StatelessWidget {
  final Color color;
  final String label;
  const _Leg({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10, height: 10,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: Color(0xFF7B7F9E), fontSize: 10)),
      ],
    );
  }
}

class _RankCard extends StatelessWidget {
  final String medal;
  final HeatmapDay day;
  const _RankCard({required this.medal, required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF222536),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(medal, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Día ${day.day}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700)),
                Text('${day.days} días',
                    style: const TextStyle(
                        color: Color(0xFF7B7F9E), fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
