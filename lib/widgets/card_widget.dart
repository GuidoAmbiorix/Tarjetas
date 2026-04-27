import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/tarjeta.dart';
import '../logic/card_logic.dart';
import '../db/db_service.dart';
import 'debt_panel.dart';
import 'heatmap_widget.dart';

class CardWidget extends StatelessWidget {
  final Tarjeta tarjeta;
  const CardWidget({super.key, required this.tarjeta});

  @override
  Widget build(BuildContext context) {
    final info = CardLogic.compute(tarjeta.corteDay, tarjeta.pagoDay);
    final di   = CardLogic.computeDebt(tarjeta.corteDay, tarjeta.pagoDay, tarjeta.paidCutISO);

    final colors = _statusColors(info.status);
    final pct = (info.daysIfBuy / info.cycleDays).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D27),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: di != null
              ? const Color(0xFFFF6584).withOpacity(.3)
              : const Color(0xFF2E3148),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Franja de color superior
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors.gradient),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tarjeta.name,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(
                              '${tarjeta.bank.isEmpty ? "Sin banco" : tarjeta.bank} · Corte día ${tarjeta.corteDay} · Pago día ${tarjeta.pagoDay}',
                              style: const TextStyle(
                                  color: Color(0xFF7B7F9E), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(context),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: const Color(0xFF7B7F9E),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),

                  // Panel de deuda automático
                  if (di != null) ...[
                    const SizedBox(height: 16),
                    DebtPanel(tarjeta: tarjeta, debtInfo: di),
                  ],

                  const SizedBox(height: 20),

                  // Número grande
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${info.daysIfBuy}',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          height: 1,
                          color: colors.main,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'días sin pagar\nsi compras hoy',
                          style: TextStyle(
                              color: Color(0xFF7B7F9E), fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Recomendación
                  Text(info.rec,
                      style: const TextStyle(
                          color: Color(0xFF9B9FC0), fontSize: 13, height: 1.5)),
                  const SizedBox(height: 16),

                  // Barra de progreso
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Aprovechamiento del ciclo',
                              style: TextStyle(
                                  color: Color(0xFF7B7F9E), fontSize: 11)),
                          Text(
                            '${(pct * 100).round()}% de ${info.cycleDays} días',
                            style: const TextStyle(
                                color: Color(0xFF7B7F9E), fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 7,
                          backgroundColor: const Color(0xFF0F1117),
                          valueColor: AlwaysStoppedAnimation(colors.main),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Pills de info
                  _InfoRow(info: info),
                  const SizedBox(height: 16),

                  // Ventana óptima
                  _OptimalWindow(info: info),
                  const SizedBox(height: 20),

                  // Divider
                  const Divider(color: Color(0xFF2E3148), height: 1),
                  const SizedBox(height: 20),

                  // Heatmap
                  HeatmapWidget(
                    corteDay: tarjeta.corteDay,
                    pagoDay: tarjeta.pagoDay,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: .05, end: 0);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D27),
        title: const Text('Eliminar tarjeta'),
        content: Text('¿Eliminar "${tarjeta.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: Color(0xFF7B7F9E))),
          ),
          TextButton(
            onPressed: () {
              DbService.instance.delete(tarjeta.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar',
                style: TextStyle(color: Color(0xFFFF6584))),
          ),
        ],
      ),
    );
  }
}

// ── Info pills ────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final CycleInfo info;
  const _InfoRow({required this.info});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM', 'es');
    String corteTxt;
    if (info.daysToCorte == 0)      corteTxt = 'Hoy';
    else if (info.daysToCorte == 1) corteTxt = 'Mañana';
    else                            corteTxt = 'en ${info.daysToCorte}d';

    return Row(
      children: [
        Expanded(child: _Pill('Próximo corte', corteTxt)),
        const SizedBox(width: 8),
        Expanded(child: _Pill('Fecha corte', fmt.format(info.nextCut))),
        const SizedBox(width: 8),
        Expanded(child: _Pill('Fecha pago', fmt.format(info.pagoDate))),
        const SizedBox(width: 8),
        Expanded(child: _Pill('Días al pago',
            info.daysToPago > 0 ? '${info.daysToPago}d' : 'Hoy vence')),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String value;
  const _Pill(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF222536),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF7B7F9E), fontSize: 9, letterSpacing: .5)),
          const SizedBox(height: 3),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

// ── Ventana óptima ────────────────────────────────────────────────────────────
class _OptimalWindow extends StatelessWidget {
  final CycleInfo info;
  const _OptimalWindow({required this.info});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE d MMM', 'es');
    final label = info.status == CardStatus.corte
        ? 'Compra a partir de'
        : 'Ventana óptima de compra';
    final value = info.status == CardStatus.corte
        ? fmt.format(info.nextCut.add(const Duration(days: 1)))
        : '${fmt.format(info.optStart)} → ${fmt.format(info.optEnd)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF222536),
        borderRadius: BorderRadius.circular(10),
        border: Border(
          left: BorderSide(
            color: info.status == CardStatus.corte
                ? const Color(0xFFFF6584)
                : const Color(0xFF43E97B),
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                letterSpacing: .7,
                color: info.status == CardStatus.corte
                    ? const Color(0xFFFF6584)
                    : const Color(0xFF43E97B),
              )),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ── Color helpers ─────────────────────────────────────────────────────────────
class _Colors {
  final Color main;
  final List<Color> gradient;
  const _Colors({required this.main, required this.gradient});
}

_Colors _statusColors(CardStatus s) {
  switch (s) {
    case CardStatus.excelente:
      return _Colors(
          main: const Color(0xFF43E97B),
          gradient: [const Color(0xFF43E97B), const Color(0xFF38F9D7)]);
    case CardStatus.bueno:
      return _Colors(
          main: const Color(0xFF6C63FF),
          gradient: [const Color(0xFF6C63FF), const Color(0xFF9C6BFF)]);
    case CardStatus.regular:
      return _Colors(
          main: const Color(0xFFFFD200),
          gradient: [const Color(0xFFF7971E), const Color(0xFFFFD200)]);
    case CardStatus.corte:
      return _Colors(
          main: const Color(0xFFFF6584),
          gradient: [const Color(0xFFFF6584), const Color(0xFFFF4757)]);
  }
}
