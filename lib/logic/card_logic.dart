/// Toda la lógica de ciclos de tarjeta — traducción directa del JS.
/// Sin dependencias de Flutter, 100% testeable.

class CycleInfo {
  final DateTime nextCut;
  final DateTime pagoDate;
  final DateTime prevCut;
  final DateTime prevPago;
  final DateTime optStart;
  final DateTime optEnd;
  final int daysToCorte;
  final int daysToPago;
  final int daysIfBuy;
  final CardStatus status;
  final String rec;
  final int cycleDays;

  const CycleInfo({
    required this.nextCut,
    required this.pagoDate,
    required this.prevCut,
    required this.prevPago,
    required this.optStart,
    required this.optEnd,
    required this.daysToCorte,
    required this.daysToPago,
    required this.daysIfBuy,
    required this.status,
    required this.rec,
    required this.cycleDays,
  });
}

enum CardStatus { excelente, bueno, regular, corte }

class DebtInfo {
  final DebtStatus status;
  final String badge;
  final int daysLeft;
  final DateTime prevCut;
  final DateTime prevPago;
  final String cutISO;

  const DebtInfo({
    required this.status,
    required this.badge,
    required this.daysLeft,
    required this.prevCut,
    required this.prevPago,
    required this.cutISO,
  });
}

enum DebtStatus { ok, urgent, hoy, vencido }

class HeatmapDay {
  final int day;
  final int days;
  const HeatmapDay({required this.day, required this.days});
}

class CardLogic {
  CardLogic._();

  static DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static int _dim(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static int daysDiff(DateTime a, DateTime b) =>
      b.difference(a).inDays;

  static DateTime addDays(DateTime d, int n) =>
      d.add(Duration(days: n));

  static String toISO(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime fromISO(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  /// Próximo día de corte >= ref
  static DateTime nextCutFrom(DateTime ref, int corteDay) {
    if (ref.day <= corteDay) {
      final max = _dim(ref.year, ref.month);
      return DateTime(ref.year, ref.month, corteDay.clamp(1, max));
    } else {
      final nm = DateTime(ref.year, ref.month + 1, 1);
      final max = _dim(nm.year, nm.month);
      return DateTime(nm.year, nm.month, corteDay.clamp(1, max));
    }
  }

  /// Fecha de pago tras un corte:
  /// pagoDay > corteDay → mismo mes | pagoDay <= corteDay → mes siguiente
  static DateTime pagoAfterCut(DateTime cut, int pagoDay) {
    if (pagoDay > cut.day) {
      return DateTime(cut.year, cut.month, pagoDay);
    } else {
      return DateTime(cut.year, cut.month + 1, pagoDay);
    }
  }

  // ── Compute cycle ────────────────────────────────────────────────────
  static CycleInfo compute(int corteDay, int pagoDay) {
    final today = _today;
    final nextCut = nextCutFrom(today, corteDay);
    final daysToCorte = daysDiff(today, nextCut);
    final pagoDate = pagoAfterCut(nextCut, pagoDay);
    final daysToPago = daysDiff(today, pagoDate);

    // Corte anterior: un mes antes del próximo corte
    final prevRaw = DateTime(nextCut.year, nextCut.month - 1, 1);
    final maxPrev = _dim(prevRaw.year, prevRaw.month);
    final prevCut = DateTime(prevRaw.year, prevRaw.month, corteDay.clamp(1, maxPrev));
    final prevPago = pagoAfterCut(prevCut, pagoDay);

    final optStart = addDays(prevCut, 1);
    final optEnd = addDays(nextCut, -1);

    // Días si compras hoy
    int daysIfBuy;
    if (!today.isAfter(nextCut)) {
      daysIfBuy = daysDiff(today, pagoDate);
    } else {
      final nncRaw = DateTime(nextCut.year, nextCut.month + 1, 1);
      final maxNnc = _dim(nncRaw.year, nncRaw.month);
      final nnc = DateTime(nncRaw.year, nncRaw.month, corteDay.clamp(1, maxNnc));
      daysIfBuy = daysDiff(today, pagoAfterCut(nnc, pagoDay));
    }

    final cycleDays = daysDiff(prevCut, pagoDate);

    CardStatus status;
    String rec;
    if (daysToCorte == 0) {
      status = CardStatus.corte;
      rec = '¡Hoy es día de corte! Espera mañana para aprovechar el ciclo completo.';
    } else if (daysIfBuy >= (cycleDays * 0.75).round()) {
      status = CardStatus.excelente;
      rec = 'Momento ideal. Comprando hoy tienes $daysIfBuy días antes de pagar.';
    } else if (daysIfBuy >= (cycleDays * 0.45).round()) {
      status = CardStatus.bueno;
      rec = 'Buen momento. Tienes $daysIfBuy días antes de pagar.';
    } else {
      status = CardStatus.regular;
      rec = 'Quedan $daysToCorte días para el corte. Esperar te daría hasta $cycleDays días.';
    }

    return CycleInfo(
      nextCut: nextCut,
      pagoDate: pagoDate,
      prevCut: prevCut,
      prevPago: prevPago,
      optStart: optStart,
      optEnd: optEnd,
      daysToCorte: daysToCorte,
      daysToPago: daysToPago,
      daysIfBuy: daysIfBuy,
      status: status,
      rec: rec,
      cycleDays: cycleDays,
    );
  }

  // ── Deuda automática ─────────────────────────────────────────────────
  /// Detecta si estamos en período de gracia del ciclo anterior.
  /// Retorna null si no hay deuda pendiente.
  static DebtInfo? computeDebt(int corteDay, int pagoDay, String? paidCutISO) {
    final info = compute(corteDay, pagoDay);
    final cutISO = toISO(info.prevCut);

    // Si ya marcó como pagado este mismo corte → sin deuda
    if (paidCutISO == cutISO) return null;

    final daysLeft = daysDiff(_today, info.prevPago);
    final inGrace = daysLeft >= 0;
    final overdue = daysLeft < 0 && daysLeft >= -60;
    if (!inGrace && !overdue) return null;

    DebtStatus ds;
    String badge;
    if (daysLeft > 7)       { ds = DebtStatus.ok;      badge = 'Pago pendiente'; }
    else if (daysLeft >= 1) { ds = DebtStatus.urgent;   badge = '¡Pago urgente!'; }
    else if (daysLeft == 0) { ds = DebtStatus.hoy;      badge = '¡Vence HOY!'; }
    else                    { ds = DebtStatus.vencido;  badge = 'Pago vencido'; }

    return DebtInfo(
      status: ds,
      badge: badge,
      daysLeft: daysLeft,
      prevCut: info.prevCut,
      prevPago: info.prevPago,
      cutISO: cutISO,
    );
  }

  // ── Heatmap ──────────────────────────────────────────────────────────
  static List<HeatmapDay> computeHeatmap(int corteDay, int pagoDay) {
    final today = _today;
    final days = _dim(today.year, today.month);
    return List.generate(days, (i) {
      final ref = DateTime(today.year, today.month, i + 1);
      final cut = nextCutFrom(ref, corteDay);
      final pago = pagoAfterCut(cut, pagoDay);
      return HeatmapDay(day: i + 1, days: daysDiff(ref, pago));
    });
  }
}
