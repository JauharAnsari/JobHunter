import 'package:flutter/material.dart';
import '../../data/models/application_model.dart';
import '../../domain/entities/job_enums.dart';

class ApplicantsPage extends StatefulWidget {
  final String jobId;
  const ApplicantsPage({super.key, required this.jobId});

  @override
  State<ApplicantsPage> createState() => _ApplicantsPageState();
}

class _ApplicantsPageState extends State<ApplicantsPage> {
  // Mock applicants
  final List<ApplicationModel> _applicants = [
    ApplicationModel(id: "1", jobId: "job1", userId: "user1", status: ApplicationStatus.applied, appliedAt: DateTime.now()),
    ApplicationModel(id: "2", jobId: "job1", userId: "user2", status: ApplicationStatus.reviewing, appliedAt: DateTime.now()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Applicants")),
      body: ListView.builder(
        itemCount: _applicants.length,
        itemBuilder: (context, index) {
          final app = _applicants[index];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text("User ID: ${app.userId}"),
            subtitle: Text("Applied: ${app.appliedAt.toString().split(' ')[0]}"),
            trailing: _buildStatusDropdown(app, index),
          );
        },
      ),
    );
  }

  Widget _buildStatusDropdown(ApplicationModel app, int index) {
    return DropdownButton<ApplicationStatus>(
      value: app.status,
      items: [
        ApplicationStatus.reviewing,
        ApplicationStatus.shortlisted,
        ApplicationStatus.rejected,
        ApplicationStatus.accepted,
      ].map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
      onChanged: (newStatus) {
        if (newStatus != null) {
          setState(() {
            _applicants[index] = ApplicationModel(
              id: app.id,
              jobId: app.jobId,
              userId: app.userId,
              status: newStatus,
              appliedAt: app.appliedAt,
            );
          });
          // Call update status API
        }
      },
    );
  }
}
