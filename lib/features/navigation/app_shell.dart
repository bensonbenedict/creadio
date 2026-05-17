import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/role_provider.dart';
import '../dashboard/creator_dashboard.dart';
import '../dashboard/provider_dashboard.dart';
import '../projects/project_list_screen.dart';
import '../chat/chat_list_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/services/chat_service.dart';

class AppShell extends ConsumerStatefulWidget {
  final String? initialRole;
  const AppShell({super.key, this.initialRole});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialRole != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(roleProvider.notifier).state = widget.initialRole;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);

    final pages = [
      role == 'creator' ? const CreatorDashboard() : const ProviderDashboard(),
      const ProjectListScreen(),
      const ChatListScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            label: 'Projects',
          ),
          BottomNavigationBarItem(
            icon: StreamBuilder<int>(
              stream: ChatService().getUnreadCountStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Icon(Icons.chat_bubble_outline);
                }
                final count = snapshot.data ?? 0;
                return Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.chat_bubble_outline),
                );
              },
            ),
            label: 'Chat',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
