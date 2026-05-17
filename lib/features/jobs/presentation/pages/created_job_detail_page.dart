import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/job_model.dart';
import '../../domain/entities/job_enums.dart';

class CreatedJobDetailPage extends StatelessWidget {
  final String jobId;
  const CreatedJobDetailPage({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    // Mocking job for now
    final job = JobModel(
      id: jobId,
      title: "VFX Artist",
      description: "Looking for someone to do magic with pixels.",
      openings: 5,
      status: JobStatus.active,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("My Job Listing")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(job.title ?? "No Title", style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    _buildStatusChip(job.status ?? JobStatus.active),
                    const SizedBox(height: 16),
                    Text("Openings: ${job.openings}"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.people),
              label: const Text("View Applicants"),
              onPressed: () => context.push('/jobs/applicants/$jobId'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.send),
              label: const Text("Offer Job"),
              onPressed: () => _showOfferJobBottomSheet(context),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text("Delete Job", style: TextStyle(color: Colors.red)),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(JobStatus status) {
    return Chip(
      label: Text(status.name.toUpperCase()),
      backgroundColor: Colors.green.withOpacity(0.2),
    );
  }

  void _showOfferJobBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const OfferJobBottomSheet(),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Job?"),
        content: const Text("Are you sure you want to delete this job listing? This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(onPressed: () {
            // Call delete API
            Navigator.pop(context);
            Navigator.pop(context);
          }, child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}

class OfferJobBottomSheet extends StatefulWidget {
  const OfferJobBottomSheet({super.key});

  @override
  State<OfferJobBottomSheet> createState() => _OfferJobBottomSheetState();
}

class _OfferJobBottomSheetState extends State<OfferJobBottomSheet> {
  final _userIdController = TextEditingController();
  final _messageController = TextEditingController();
  DateTime? _expiresAt;
  OfferSource _source = OfferSource.job_board;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Offer Job", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(controller: _userIdController, decoration: const InputDecoration(labelText: "User ID")),
          TextField(controller: _messageController, decoration: const InputDecoration(labelText: "Message"), maxLines: 2),
          const SizedBox(height: 16),
          DropdownButtonFormField<OfferSource>(
            value: _source,
            items: OfferSource.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
            onChanged: (v) => setState(() => _source = v!),
            decoration: const InputDecoration(labelText: "Source"),
          ),
          ListTile(
            title: Text(_expiresAt == null ? "Select Expiry Date" : "Expires: ${_expiresAt.toString().split(' ')[0]}"),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final picked = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 7)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 30)));
              if (picked != null) setState(() => _expiresAt = picked);
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Send Offer")),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
