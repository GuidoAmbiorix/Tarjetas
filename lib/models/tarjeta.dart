import 'package:isar/isar.dart';

part 'tarjeta.g.dart';

@collection
class Tarjeta {
  Id id = Isar.autoIncrement;

  late String name;
  late String bank;

  /// Día del mes en que cierra el ciclo (1–31)
  late int corteDay;

  /// Día del mes límite para pagar (1–31)
  late int pagoDay;

  /// Monto del último corte (null = no registrado aún)
  double? debtAmount;

  /// ISO del corte previo ya marcado como pagado.
  /// Si coincide con el corte actual anterior → no mostrar deuda.
  String? paidCutISO;
}
