import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'chat/chat_screen.dart';
import 'rag/rag_screen.dart';
import 'profile/profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentTab = 0;

  final List<Widget> _screens = const [
    ChatScreen(),
    RagScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() => Container(
    decoration: const BoxDecoration(
      color: AppTheme.bgCard,
      border: Border(top: BorderSide(color: AppTheme.border)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.chat_bubble_rounded,
                Icons.chat_bubble_outline_rounded, 'Chat'),
            _navItem(1, Icons.manage_search_rounded,
                Icons.manage_search_rounded, 'RAG'),
            _navItem(2, Icons.person_rounded,
                Icons.person_outline_rounded, 'Profile'),
          ],
        ),
      ),
    ),
  );

  Widget _navItem(int idx, IconData active, IconData inactive, String label) {
    final isActive = _currentTab == idx;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.accentGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? active : inactive,
              color: isActive ? AppTheme.accent : AppTheme.textMuted,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppTheme.accent : AppTheme.textMuted,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}