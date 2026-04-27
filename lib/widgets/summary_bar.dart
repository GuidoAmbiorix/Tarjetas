import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tarjeta.dart';
import '../logic/card_logic.dart';

class SummaryBar extends StatelessWidget {
  final List<Tarjeta> cards;
  const SummaryBar({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    int bestDays = 0;
    int totalDays = 0;
    double debtTotal = 0;
    int debtCount = 0;
    int nextEventDays = 9999;
    String nextEventLabel = '-';

    for (final c in cards) {
      final info = CardLogic.compute(c.corteDay, c.pagoDay);
      if (info.daysIfBuy > bestDays) bestDays = info.daysIfBuy;
      totalDays += info.daysIfBuy;

      if (info.daysToCorte >= 0 && info.daysToCorte < nextEventDays) {
        nextEventDays = info.daysToCorte;
        nextEventLabel = 'corte ${info.daysToCorte}d';
      }
      if (info.daysToPago > 0 && info.daysToPago < nextEventDays) {
        nextEventDays = info.daysToPago;
        nextEventLabel = 'pago ${info.daysToPago}d';
      }

      final di = CardLogic.computeDebt(c.corteDay, c.pagoDay, c.paidCutISO);
      if (di != null) {
        if (c.debtAmount != null) debtTotal += c.debtAmount!;
        debtCount++;
        if (di.daysLeft >= 0 && di.daysLeft < nextEventDays) {
          nextEventDays = di.daysLeft;
          nextEventLabel = 'deuda ${di.daysLeft}d';
        }
      }
    }

    final avg = cards.isEmpty ? 0 : (totalDays / cards.length).round();
    final moneyFmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$', decimalDigits: 0);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Stat(label: 'Tarjetas', value: '${cards.length}'),
          const SizedBox(width: 10),
          _Stat(label: 'Mejor hoy', value: '${bestDays}d'),
          const SizedBox(width: 10),
          _Stat(label: 'Próximo', value: nextEventLabel),
          const SizedBox(width: 10),
          _Stat(label: 'Promedio', value: '${avg}d'),
          const SizedBox(width: 10),
          _Stat(
            label: 'Deuda total',
            value: debtTotal > 0 ? moneyFmt.format(debtTotal) : '\$0',
            isDebt: debtCount > 0,
          ),
          const SizedBox(width: 10),
          _Stat(
            label: 'Con deuda',
            value: '$debtCount',
            isDebt: debtCount > 0,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final bool isDebt;
  const _Stat({required this.label, required this.value, this.isDebt = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDebt
            ? const Color(0xFFFF6584).withOpacity(.07)
            : const Color(0xFF1A1D27),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDebt
              ? const Color(0xFFFF6584).withOpacity(.25)
              : const Color(0xFF2E3148),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDebt ? const Color(0xFFFF6584) : const Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF7B7F9E),
              letterSpacing: .5,
            ),
          ),
        ],
      ),
    );
  }
}
