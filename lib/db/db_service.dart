import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/tarjeta.dart';

class DbService {
  DbService._();
  static final DbService instance = DbService._();

  late Isar _isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [TarjetaSchema],
      directory: dir.path,
    );
  }

  // ── Reactive stream — la UI se reconstruye sola cuando hay cambios ──
  Stream<List<Tarjeta>> watchAll() =>
      _isar.tarjetas.where().watch(fireImmediately: true);

  // ── CRUD ──────────────────────────────────────────────────────────────
  Future<void> save(Tarjeta tarjeta) =>
      _isar.writeTxn(() => _isar.tarjetas.put(tarjeta));

  Future<void> delete(Id id) =>
      _isar.writeTxn(() => _isar.tarjetas.delete(id));

  Future<void> updateDebtAmount(Id id, double? amount) async {
    await _isar.writeTxn(() async {
      final card = await _isar.tarjetas.get(id);
      if (card == null) return;
      card.debtAmount = amount;
      await _isar.tarjetas.put(card);
    });
  }

  Future<void> markPaid(Id id, String cutISO) async {
    await _isar.writeTxn(() async {
      final card = await _isar.tarjetas.get(id);
      if (card == null) return;
      card.paidCutISO = cutISO;
      card.debtAmount = null;
      await _isar.tarjetas.put(card);
    });
  }
}
