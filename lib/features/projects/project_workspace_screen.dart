import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/milestone_service.dart';
import '../../core/services/project_service.dart';
import '../chat/chat_screen.dart';
import 'leave_review_screen.dart';

class ProjectWorkspaceScreen extends StatefulWidget {
  final Map project;
  final bool isCreator;

  const ProjectWorkspaceScreen({
    super.key,
    required this.project,
    required this.isCreator,
  });

  @override
  State<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends State<ProjectWorkspaceScreen> {
  final MilestoneService milestoneService = MilestoneService();
  final ProjectService projectService = ProjectService();

  late Future<List<Map<String, dynamic>>> milestonesFuture;
  late String projectStatus;

  @override
  void initState() {
    super.initState();
    projectStatus = widget.project['status'] ?? 'active';
    milestonesFuture = milestoneService.getProjectMilestones(
      widget.project['id'],
    );
    _refreshProjectStatus();
  }

  Future<void> _refreshProjectStatus() async {
    try {
      final res = await Supabase.instance.client
          .from('projects')
          .select('status')
          .eq('id', widget.project['id'])
          .maybeSingle();

      if (res != null && mounted) {
        setState(() {
          projectStatus = res['status'];
        });
      }
    } catch (e) {
      debugPrint('Error refreshing project status: $e');
    }
  }

  void refreshMilestones() {
    setState(() {
      milestonesFuture = milestoneService.getProjectMilestones(
        widget.project['id'],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCreator = widget.isCreator;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Project Workspace',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 Project Info
            Text(
              widget.project['title'],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Budget: \$${widget.project['budget']}',
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 20),

            /// 🔹 Status Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Project Status: ${projectStatus.toUpperCase()}',
                style: const TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 30),

            /// 🔹 MILESTONES
            const Text(
              'Milestones',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: milestonesFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Error loading milestones',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final milestones = snapshot.data!;

                  if (milestones.isEmpty) {
                    return const Center(
                      child: Text(
                        'No milestones yet',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: milestones.length,
                    itemBuilder: (context, i) {
                      final m = milestones[i];
                      final status = m['status'] ?? 'pending';
                      final submissionData = m['submission_data'];

                      return Card(
                        color: Colors.white10,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m['title'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${m['amount']}',
                                style: const TextStyle(color: Colors.white70),
                              ),

                              // Show Feedback if rejected
                              if (status == 'changes_requested' &&
                                  m['feedback'] != null)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.2),
                                      border: Border.all(color: Colors.red),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'CHANGES REQUESTED:',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          m['feedback'],
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              if (submissionData != null)
                                Builder(
                                  builder: (context) {
                                    final lines = submissionData
                                        .toString()
                                        .split('\n');
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        top: 8,
                                        bottom: 8,
                                      ),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: Colors.blue.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Submission:',
                                              style: TextStyle(
                                                color: Colors.blueAccent,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            ...lines.map((line) {
                                              final trimmed = line.trim();
                                              if (trimmed.isEmpty) {
                                                return const SizedBox.shrink();
                                              }

                                              if (trimmed.startsWith('http')) {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 4,
                                                      ),
                                                  child: ElevatedButton.icon(
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          Colors.white10,
                                                      foregroundColor:
                                                          Colors.white,
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 8,
                                                          ),
                                                      minimumSize: const Size(
                                                        0,
                                                        36,
                                                      ),
                                                    ),
                                                    icon: const Icon(
                                                      Icons.link,
                                                      size: 16,
                                                    ),
                                                    label: const Text(
                                                      'View Attachment',
                                                    ),
                                                    onPressed: () async {
                                                      final messenger =
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          );
                                                      final Uri url = Uri.parse(
                                                        trimmed,
                                                      );
                                                      if (await canLaunchUrl(
                                                        url,
                                                      )) {
                                                        await launchUrl(
                                                          url,
                                                          mode: LaunchMode
                                                              .externalApplication,
                                                        );
                                                      } else {
                                                        if (mounted) {
                                                          messenger.showSnackBar(
                                                            const SnackBar(
                                                              content: Text(
                                                                'Could not open link',
                                                              ),
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    },
                                                  ),
                                                );
                                              } else {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 2,
                                                      ),
                                                  child: Text(
                                                    trimmed,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                );
                                              }
                                            }),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),

                              const SizedBox(height: 10),

                              if (!isCreator &&
                                  (status == 'pending' ||
                                      status == 'changes_requested'))
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                  ),
                                  onPressed: () async {
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    final result = await _showSubmissionDialog(
                                      context,
                                    );

                                    if (result != null && result.isNotEmpty) {
                                      await milestoneService.submitMilestone(
                                        m['id'],
                                        result,
                                      );
                                      refreshMilestones();
                                      if (mounted) {
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Work Submitted Successfully!',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Text(
                                    status == 'changes_requested'
                                        ? 'Resubmit Work'
                                        : 'Submit Work',
                                  ),
                                )
                              /// 🟢 CREATOR ACTION
                              else if (isCreator && status == 'submitted')
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        onPressed: () async {
                                          await milestoneService
                                              .approveMilestone(m['id']);
                                          // Check completion...
                                          final updatedMilestones =
                                              await milestoneService
                                                  .getProjectMilestones(
                                                    widget.project['id'],
                                                  );
                                          final allDone = updatedMilestones
                                              .every(
                                                (ms) =>
                                                    ms['status'] == 'approved',
                                              );
                                          if (allDone) {
                                            await projectService
                                                .updateProjectStatus(
                                                  widget.project['id'],
                                                  'completed',
                                                );
                                            setState(() {
                                              projectStatus = 'completed';
                                            });

                                            if (!context.mounted) return;
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => LeaveReviewScreen(
                                                  project:
                                                      Map<String, dynamic>.from(
                                                        widget.project,
                                                      ),
                                                  revieweeId: widget
                                                      .project['assigned_provider_id'],
                                                  revieweeName: 'Provider',
                                                ),
                                              ),
                                            );
                                          }
                                          refreshMilestones();
                                        },
                                        child: const Text('Approve'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                        ),
                                        onPressed: () async {
                                          final feedbackController =
                                              TextEditingController();
                                          final feedback = await showDialog<String>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text(
                                                'Request Changes',
                                              ),
                                              content: TextField(
                                                controller: feedbackController,
                                                decoration: const InputDecoration(
                                                  hintText:
                                                      'Explain what needs to be improved...',
                                                  border: OutlineInputBorder(),
                                                ),
                                                maxLines: 3,
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        feedbackController.text
                                                            .trim(),
                                                      ),
                                                  child: const Text(
                                                    'Send Request',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (feedback != null &&
                                              feedback.isNotEmpty) {
                                            await milestoneService
                                                .rejectMilestone(
                                                  m['id'],
                                                  feedback,
                                                );
                                            refreshMilestones();
                                          }
                                        },
                                        child: const Text('Reject'),
                                      ),
                                    ),
                                  ],
                                )
                              /// STATUS LABEL
                              else
                                Text(
                                  'Status: ${status.toUpperCase().replaceAll('_', ' ')}',
                                  style: TextStyle(
                                    color: status == 'approved'
                                        ? Colors.green
                                        : (status == 'changes_requested'
                                              ? Colors.redAccent
                                              : Colors.orange),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              if (status == 'approved' && !isCreator)
                                Container(
                                  margin: const EdgeInsets.only(top: 8),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.green.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: Colors.greenAccent,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Funds Credited to Wallet. Withdrawable upon project completion.',
                                          style: TextStyle(
                                            color: Colors.greenAccent,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            /// 🔹 Chat Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        projectId: widget.project['id'],
                        currentUserId:
                            Supabase.instance.client.auth.currentUser!.id,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.chat),
                label: const Text('Open Chat'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showSubmissionDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final List<XFile> selectedFiles = [];
        final linkController = TextEditingController();
        bool isUploading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Submit Work'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: linkController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Add a description or external links...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.image),
                            label: const Text('Add Images'),
                            onPressed: isUploading
                                ? null
                                : () async {
                                    final ImagePicker picker = ImagePicker();
                                    final List<XFile> images = await picker
                                        .pickMultiImage();
                                    if (images.isNotEmpty) {
                                      setState(() {
                                        selectedFiles.addAll(images);
                                      });
                                    }
                                  },
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.videocam),
                            label: const Text('Add Video'),
                            onPressed: isUploading
                                ? null
                                : () async {
                                    final ImagePicker picker = ImagePicker();
                                    final XFile? video = await picker.pickVideo(
                                      source: ImageSource.gallery,
                                    );
                                    if (video != null) {
                                      setState(() {
                                        selectedFiles.add(video);
                                      });
                                    }
                                  },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (selectedFiles.isNotEmpty)
                        Column(
                          children: selectedFiles.map((file) {
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.attachment, size: 20),
                              title: Text(
                                file.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: isUploading
                                    ? null
                                    : () {
                                        setState(() {
                                          selectedFiles.remove(file);
                                        });
                                      },
                              ),
                            );
                          }).toList(),
                        ),
                      if (isUploading)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: LinearProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isUploading ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isUploading
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);

                          if (linkController.text.trim().isEmpty &&
                              selectedFiles.isEmpty) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please add a description or attach files.',
                                ),
                              ),
                            );
                            return;
                          }
                          setState(() {
                            isUploading = true;
                          });
                          try {
                            final List<String> uploadedUrls = [];
                            for (var file in selectedFiles) {
                              final url = await milestoneService.uploadProof(
                                File(file.path),
                              );
                              uploadedUrls.add(url);
                            }
                            final StringBuffer sb = StringBuffer();
                            if (linkController.text.trim().isNotEmpty) {
                              sb.writeln(linkController.text.trim());
                              sb.writeln('');
                            }
                            if (uploadedUrls.isNotEmpty) {
                              sb.writeln('Attachments:');
                              for (var url in uploadedUrls) {
                                sb.writeln(url);
                              }
                            }
                            if (mounted) {
                              navigator.pop(sb.toString());
                            }
                          } catch (e) {
                            if (context.mounted) {
                              setState(() {
                                isUploading = false;
                              });
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e.toString().replaceAll('Exception: ', ''),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
