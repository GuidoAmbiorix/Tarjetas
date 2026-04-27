import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/tarjeta.dart';
import '../logic/card_logic.dart';
import '../db/db_service.dart';

class DebtPanel extends StatefulWidget {
  final Tarjeta tarjeta;
  final DebtInfo debtInfo;
  const DebtPanel({super.key, required this.tarjeta, required this.debtInfo});

  @override
  State<DebtPanel> createState() => _DebtPanelState();
}

class _DebtPanelState extends State<DebtPanel> {
  bool _editing = false;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.tarjeta.debtAmount != null) {
      _ctrl.text = widget.tarjeta.debtAmount!.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  _PanelStyle get _style => _panelStyle(widget.debtInfo.status);

  @override
  Widget build(BuildContext context) {
    final di = widget.debtInfo;
    final fmt = DateFormat('d MMM yyyy', 'es');
    final moneyFmt = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final hasAmt = widget.tarjeta.debtAmount != null;

    String daysNum, daysLabel;
    if (di.daysLeft > 0) {
      daysNum   = '${di.daysLeft}';
      daysLabel = di.daysLeft == 1 ? 'día restante' : 'días restantes';
    } else if (di.daysLeft == 0) {
      daysNum = '!'; daysLabel = 'vence hoy';
    } else {
      daysNum   = '${di.daysLeft.abs()}';
      daysLabel = di.daysLeft.abs() == 1 ? 'día vencido' : 'días vencidos';
    }

    Widget panel = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _style.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _style.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _style.color.withOpacity(.15),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    color: _style.color, shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(di.badge,
                    style: TextStyle(
                        color: _style.color,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .7)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Monto + countdown
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasAmt && !_editing)
                      Text(
                        moneyFmt.format(widget.tarjeta.debtAmount),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _style.color,
                          height: 1,
                        ),
                      )
                    else if (!_editing)
                      Text('Sin monto registrado',
                          style: TextStyle(
                              color: _style.color.withOpacity(.7),
                              fontSize: 14,
                              fontStyle: FontStyle.italic))
                    ,
                    // Campo de edición
                    if (_editing) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              autofocus: true,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                              ],
                              style: TextStyle(
                                  color: _style.color,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700),
                              decoration: InputDecoration(
                                hintText: '0.00',
                                hintStyle: TextStyle(
                                    color: _style.color.withOpacity(.4)),
                                prefixText: '\$ ',
                                prefixStyle: TextStyle(color: _style.color),
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _saveAmount(),
                            ),
                          ),
                          TextButton(
                            onPressed: _saveAmount,
                            child: const Text('Guardar'),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _editing = false),
                            child: const Text('Cancelar',
                                style: TextStyle(color: Color(0xFF7B7F9E))),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Vence el ${fmt.format(di.prevPago)} · Corte del ${fmt.format(di.prevCut)}',
                      style: const TextStyle(
                          color: Color(0xFF7B7F9E), fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Countdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(daysNum,
                      style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: _style.color,
                          height: 1)),
                  Text(daysLabel,
                      style: const TextStyle(
                          color: Color(0xFF7B7F9E), fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Actions
          if (!_editing)
            Row(
              children: [
                _ActionBtn(
                  label: '✓ Marcar como pagado',
                  color: const Color(0xFF43E97B),
                  onTap: () => DbService.instance.markPaid(
                      widget.tarjeta.id, di.cutISO),
                ),
                const SizedBox(width: 8),
                _ActionBtn(
                  label: hasAmt ? 'Editar monto' : '+ Agregar monto',
                  color: const Color(0xFF7B7F9E),
                  onTap: () => setState(() {
                    _editing = true;
                    if (widget.tarjeta.debtAmount != null) {
                      _ctrl.text = widget.tarjeta.debtAmount!.toStringAsFixed(2);
                    }
                  }),
                ),
              ],
            ),
        ],
      ),
    );

    // Pulsar si urgente o vence hoy
    if (di.status == DebtStatus.urgent || di.status == DebtStatus.hoy) {
      panel = panel
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .custom(
            duration: di.status == DebtStatus.hoy ? 800.ms : 1600.ms,
            builder: (ctx, val, child) => Opacity(
              opacity: 0.55 + val * 0.45,
              child: child,
            ),
          );
    }

    return panel;
  }

  void _saveAmount() {
    final v = double.tryParse(_ctrl.text);
    if (v == null || v <= 0) return;
    DbService.instance.updateDebtAmount(widget.tarjeta.id, v);
    setState(() => _editing = false);
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: color.withOpacity(.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(.3)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ── Estilos por estado ────────────────────────────────────────────────────────
class _PanelStyle {
  final Color bg, border, color;
  const _PanelStyle({required this.bg, required this.border, required this.color});
}

_PanelStyle _panelStyle(DebtStatus s) {
  switch (s) {
    case DebtStatus.ok:
      return _PanelStyle(
          bg: const Color(0xFFFFD200).withOpacity(.07),
          border: const Color(0xFFFFD200).withOpacity(.22),
          color: const Color(0xFFFFD200));
    case DebtStatus.urgent:
      return _PanelStyle(
          bg: const Color(0xFFF7971E).withOpacity(.09),
          border: const Color(0xFFF7971E).withOpacity(.32),
          color: const Color(0xFFF7971E));
    case DebtStatus.hoy:
      return _PanelStyle(
          bg: const Color(0xFFFF6584).withOpacity(.11),
          border: const Color(0xFFFF6584).withOpacity(.42),
          color: const Color(0xFFFF6584));
    case DebtStatus.vencido:
      return _PanelStyle(
          bg: const Color(0xFFDC1E1E).withOpacity(.1),
          border: const Color(0xFFDC1E1E).withOpacity(.4),
          color: const Color(0xFFFF4444));
  }
}
