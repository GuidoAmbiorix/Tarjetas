import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_service.dart';
import '../models/tarjeta.dart';
import '../logic/card_logic.dart';
import '../widgets/card_widget.dart';
import '../widgets/add_card_sheet.dart';
import '../widgets/summary_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dateStr = DateFormat("EEEE d 'de' MMMM yyyy", 'es').format(today);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      body: SafeArea(
        child: StreamBuilder<List<Tarjeta>>(
          stream: DbService.instance.watchAll(),
          builder: (context, snapshot) {
            final cards = snapshot.data ?? [];

            return CustomScrollView(
              slivers: [
                // ── App bar ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (b) => const LinearGradient(
                                    colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                                  ).createShader(b),
                                  child: const Text(
                                    'Mis Tarjetas',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    color: Color(0xFF7B7F9E),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            // Botón agregar
                            GestureDetector(
                              onTap: () => _showAddSheet(context),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF6C63FF), Color(0xFF9C6BFF)],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6C63FF).withOpacity(.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Summary bar
                        if (cards.isNotEmpty) SummaryBar(cards: cards),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),

                // ── Lista de tarjetas ─────────────────────────────────
                if (cards.isEmpty)
                  SliverFillRemaining(
                    child: _EmptyState(onAdd: () => _showAddSheet(context)),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: CardWidget(tarjeta: cards[i]),
                        ),
                        childCount: cards.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddCardSheet(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.credit_card_off_rounded,
              size: 72, color: const Color(0xFF7B7F9E).withOpacity(.4)),
          const SizedBox(height: 16),
          const Text(
            'Sin tarjetas aún',
            style: TextStyle(
              color: Color(0xFF7B7F9E),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Agrega tu primera tarjeta\npara empezar a optimizar',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF7B7F9E), fontSize: 14),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Agregar tarjeta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}
