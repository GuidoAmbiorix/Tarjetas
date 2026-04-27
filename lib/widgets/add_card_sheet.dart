import 'package:flutter/material.dart';
import '../db/db_service.dart';
import '../models/tarjeta.dart';

class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key});

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _nameCtrl = TextEditingController();
  final _bankCtrl = TextEditingController();
  int _corteDay = 14;
  int _pagoDay  = 6;
  bool _saving  = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bankCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D27),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0xFF2E3148))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF2E3148),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),

          const Text('Nueva tarjeta',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),

          // Nombre
          _Field(
            label: 'Nombre / Apodo',
            controller: _nameCtrl,
            hint: 'Ej: Visa Oro',
            autofocus: true,
          ),
          const SizedBox(height: 12),

          // Banco
          _Field(
            label: 'Banco',
            controller: _bankCtrl,
            hint: 'Ej: BBVA',
          ),
          const SizedBox(height: 12),

          // Corte + Pago en fila
          Row(
            children: [
              Expanded(
                child: _DayPicker(
                  label: 'Día de corte',
                  value: _corteDay,
                  onChanged: (v) => setState(() => _corteDay = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DayPicker(
                  label: 'Día límite de pago',
                  value: _pagoDay,
                  onChanged: (v) => setState(() => _pagoDay = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Botón guardar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Agregar tarjeta',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _nameCtrl.requestFocus();
      return;
    }
    if (_corteDay == _pagoDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El día de pago no puede ser igual al día de corte.'),
          backgroundColor: Color(0xFFFF6584),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final card = Tarjeta()
      ..name     = name
      ..bank     = _bankCtrl.text.trim()
      ..corteDay = _corteDay
      ..pagoDay  = _pagoDay;

    await DbService.instance.save(card);
    if (mounted) Navigator.pop(context);
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool autofocus;
  const _Field({
    required this.label,
    required this.controller,
    this.hint = '',
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                color: Color(0xFF7B7F9E), fontSize: 10, letterSpacing: .5)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          autofocus: autofocus,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF7B7F9E)),
            filled: true,
            fillColor: const Color(0xFF0F1117),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2E3148)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2E3148)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF6C63FF)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            isDense: true,
          ),
        ),
      ],
    );
  }
}

class _DayPicker extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _DayPicker({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                color: Color(0xFF7B7F9E), fontSize: 10, letterSpacing: .5)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1117),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2E3148)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              dropdownColor: const Color(0xFF1A1D27),
              isExpanded: true,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              items: List.generate(
                  31,
                  (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('Día ${i + 1}'),
                      )),
              onChanged: (v) { if (v != null) onChanged(v); },
            ),
          ),
        ),
      ],
    );
  }
}
