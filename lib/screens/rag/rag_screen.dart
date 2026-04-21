import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../models/rag_result.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'rag_result_card.dart';
import 'strategy_guide.dart';

class RagScreen extends StatefulWidget {
  const RagScreen({super.key});

  @override
  State<RagScreen> createState() => _RagScreenState();
}

class _RagScreenState extends State<RagScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _queryCtrl = TextEditingController();

  String _strategy = 'hybrid_multi';
  bool _loading    = false;
  RagResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _query() async {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) return;

    setState(() { _loading = true; _result = null; _error = null; });

    try {
      final res = await ApiService.ragQuery(query: q, strategy: _strategy);
      setState(() => _result = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RAG Search'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.accent,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textMuted,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'Query'),
            Tab(text: 'Strategies'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildQueryTab(),
          const StrategyGuide(),
        ],
      ),
    );
  }

  Widget _buildQueryTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Retrieval Strategy'),
        const SizedBox(height: 10),
        _strategyScroll(),
        const SizedBox(height: 20),

        TextField(
          controller: _queryCtrl,
          style: const TextStyle(color: AppTheme.textPrimary),
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(
            hintText: 'Apne documents ke baare mein kuch poocho...',
          ),
          onSubmitted: (_) => _query(),
        ),
        const SizedBox(height: 12),

        LoadingButton(
          loading: _loading,
          label: 'Search Documents',
          icon: Icons.search_rounded,
          onPressed: _query,
        ),
        const SizedBox(height: 24),

        if (_error != null)
          ErrorBanner(message: _error!)
        else if (_result != null)
          RagResultCard(result: _result!),
      ],
    ),
  );

  Widget _strategyScroll() => SizedBox(
    height: 38,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: AppConfig.ragStrategies.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final s      = AppConfig.ragStrategies[i];
        final active = s == _strategy;
        return GestureDetector(
          onTap: () => setState(() => _strategy = s),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppTheme.accent : AppTheme.bgElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: active ? AppTheme.accent : AppTheme.border),
            ),
            child: Text(
              s.replaceAll('_', ' '),
              style: TextStyle(
                color: active ? Colors.white : AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      },
    ),
  );
}