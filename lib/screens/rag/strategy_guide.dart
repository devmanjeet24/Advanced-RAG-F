import 'package:flutter/material.dart';
import '../../config/theme.dart';

class StrategyGuide extends StatelessWidget {
  const StrategyGuide({super.key});

  static const List<_StrategyInfo> _strategies = [
    _StrategyInfo(
      emoji: '🔀',
      title: 'Hybrid Multi',
      key: 'hybrid_multi',
      desc:
          'Best quality. Multi-query + step-back + BM25 + vector search + RRF fusion. Default use karo.',
      color: AppTheme.success,
    ),
    _StrategyInfo(
      emoji: '🔍',
      title: 'Basic',
      key: 'basic',
      desc: 'Simple vector similarity search. Fastest but least accurate.',
      color: AppTheme.textMuted,
    ),
    _StrategyInfo(
      emoji: '🧠',
      title: 'HyDE',
      key: 'hyde',
      desc:
          'Pehle ek hypothetical answer generate karta hai, phir usse search karta hai. Abstract queries ke liye best.',
      color: AppTheme.accent,
    ),
    _StrategyInfo(
      emoji: '🔁',
      title: 'Multi Query',
      key: 'multi_query',
      desc: '3 query variants generate karta hai + RRF fusion. Basic se better recall.',
      color: AppTheme.warning,
    ),
    _StrategyInfo(
      emoji: '🧩',
      title: 'Decompose',
      key: 'decompose',
      desc:
          'Complex query ko sub-questions mein todta hai, har ek ka jawab deta hai, phir synthesize karta hai.',
      color: Color(0xFFEC4899),
    ),
    _StrategyInfo(
      emoji: '⬆️',
      title: 'Step Back',
      key: 'step_back',
      desc:
          'Query ko ek higher-level question mein abstract karta hai broader context retrieve karne ke liye.',
      color: Color(0xFF14B8A6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _strategies.length,
      itemBuilder: (_, i) => _StrategyCard(info: _strategies[i]),
    );
  }
}

class _StrategyInfo {
  final String emoji;
  final String title;
  final String key;
  final String desc;
  final Color color;

  const _StrategyInfo({
    required this.emoji,
    required this.title,
    required this.key,
    required this.desc,
    required this.color,
  });
}

class _StrategyCard extends StatelessWidget {
  final _StrategyInfo info;
  const _StrategyCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(info.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(info.title,
                  style: TextStyle(
                      color: info.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: info.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(info.key,
                    style: TextStyle(
                        color: info.color,
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(info.desc,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.5)),
        ],
      ),
    );
  }
}