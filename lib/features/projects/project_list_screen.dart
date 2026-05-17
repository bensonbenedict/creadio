import 'package:flutter/material.dart';
import '../../core/services/project_service.dart';
import 'project_card.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final ProjectService _projectService = ProjectService();
  late Future<List<Map<String, dynamic>>> _projectsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _selectedPlatform = 'All';

  final List<String> _platforms = [
    'All',
    'YouTube',
    'Instagram',
    'TikTok',
    'Podcast',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadProjects() {
    setState(() {
      _projectsFuture = _projectService.fetchProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Browse Projects',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search projects...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) => setState(() {}), // Trigger rebuild
            ),
          ),

          // 🏷️ Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _platforms.map((platform) {
                final isSelected = _selectedPlatform == platform;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(platform),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPlatform = platform;
                      });
                    },
                    backgroundColor: Colors.grey[800],
                    selectedColor: Colors.blueAccent,
                    labelStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide.none,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // 📋 Project List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _loadProjects(),
              color: Colors.white,
              backgroundColor: Colors.grey[900],
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _projectsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading projects',
                        style: TextStyle(color: Colors.red[400]),
                      ),
                    );
                  }

                  final allProjects = snapshot.data ?? [];

                  // 🧹 Filter Logic
                  final filteredProjects = allProjects.where((project) {
                    final title = (project['title'] ?? '')
                        .toString()
                        .toLowerCase();
                    final platform = (project['platform'] ?? 'General')
                        .toString();
                    final query = _searchController.text.toLowerCase();

                    final matchesSearch = title.contains(query);
                    final matchesPlatform =
                        _selectedPlatform == 'All' ||
                        platform == _selectedPlatform;

                    return matchesSearch && matchesPlatform;
                  }).toList();

                  if (filteredProjects.isEmpty) {
                    return const Center(
                      child: Text(
                        'No matching projects',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredProjects.length,
                    itemBuilder: (context, index) {
                      final project = filteredProjects[index];
                      return ProjectCard(
                        projectId: project['id'],
                        title: project['title'] ?? 'Untitled',
                        platform: project['platform'] ?? 'General',
                        budget: '\$${project['budget']}',
                        type: project['status'] == 'open'
                            ? 'Open'
                            : (project['status'] ?? 'Unknown'),
                        description: project['description'] ?? '',
                        onProjectUpdated: _loadProjects,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
