import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/rag_result.dart';

class RagResultCard extends StatelessWidget {
  final RagResult result;
  const RagResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Meta badges ──
        Row(
          children: [
            _badge(result.strategy.toUpperCase(), AppTheme.accent),
            const SizedBox(width: 8),
            if (result.totalRetrieved != null)
              Text(
                '${result.totalRetrieved} chunks retrieved',
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 12),
              ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Answer card ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: AppTheme.accent, size: 16),
                  SizedBox(width: 6),
                  Text('Answer',
                      style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),
              SelectableText(
                result.answer.isNotEmpty ? result.answer : 'No answer found.',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  height: 1.65,
                ),
              ),
            ],
          ),
        ),

        // ── Sources ──
        if (result.sources.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Sources',
              style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...result.sources.asMap().entries.map(
            (e) => _sourceChunk(e.key + 1, e.value),
          ),
        ],
      ],
    );
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Text(label,
        style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5)),
  );

  Widget _sourceChunk(int idx, String text) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.accentGlow,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('$idx',
              style: const TextStyle(
                  color: AppTheme.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.5),
              maxLines: 5,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}