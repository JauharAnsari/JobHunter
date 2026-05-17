import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/job_model.dart';
import '../../data/models/location_model.dart';
import '../../data/models/salary_model.dart';
import '../../domain/entities/job_enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobhunter/injection_container.dart';
import '../../domain/repositories/job_repository.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;
  final bool? isSaved;
  const JobDetailPage({super.key, required this.jobId, this.isSaved});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  bool _wasChanged = false;
  JobModel? _job;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchJob();
  }

  Future<void> _fetchJob() async {
    try {
      final job = await sl<JobRepository>().getJobInfo(widget.jobId);
      if (mounted) {
        setState(() {
          _job = job;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _fetchJob();
                },
                child: const Text("Retry"),
              )
            ],
          ),
        ),
      );
    }

    final job = _job!;

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop && _wasChanged) {
          // Note: with go_router context.pop(result) is better, 
          // but PopScope handles system back. 
          // However, results in PopScope are tricky in newer Flutter.
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Job Details"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(_wasChanged),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.title ?? "No Title", style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("${job.location?.city}, ${job.location?.state}", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildInfoCard(context, Icons.money, "Salary", "${job.salary?.min ?? 0} - ${job.salary?.max ?? 0}"),
                  const SizedBox(width: 8),
                  _buildInfoCard(context, Icons.work_outline, "Experience", job.experienceLevel?.name ?? "Any"),
                ],
              ),
              const SizedBox(height: 24),
              Text("Skills", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: (job.skills ?? []).map((s) => Chip(label: Text(s))).toList()),
              const SizedBox(height: 24),
              Text("Description", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(job.description ?? "No Description"),
              const SizedBox(height: 24),
              if (job.requirements != null) ...[
                Text("Requirements", style: Theme.of(context).textTheme.titleLarge),
                ...job.requirements!.map((r) => Padding(padding: const EdgeInsets.only(top: 4), child: Text("• $r"))),
              ],
              const SizedBox(height: 80), // Space for bottom row
            ],
          ),
        ),
        bottomSheet: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Row(
            children: [
              SaveJobButton(
                jobId: widget.jobId, 
                initialIsSaved: job.isSaved ?? widget.isSaved ?? false,
                onChanged: () => setState(() => _wasChanged = true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 50)),
                  onPressed: () => _showApplyBottomSheet(context),
                  child: const Text("Apply Now"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  void _showApplyBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ApplyBottomSheet(jobId: widget.jobId),
    ).then((result) {
      if (result == 'applied') {
        setState(() => _wasChanged = true);
        if (mounted) context.pop('applied');
      }
    });
  }
}

class SaveJobButton extends StatefulWidget {
  final String jobId;
  final bool initialIsSaved;
  final VoidCallback? onChanged;

  const SaveJobButton({
    super.key,
    required this.jobId,
    this.initialIsSaved = false,
    this.onChanged,
  });

  @override
  State<SaveJobButton> createState() => _SaveJobButtonState();
}

class _SaveJobButtonState extends State<SaveJobButton> {
  late bool _isSaved;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.initialIsSaved;
  }

  void _toggleSave() {
    // Optimistic UI update
    setState(() {
      _isSaved = !_isSaved;
      _isLoading = true;
    });
    context.read<JobBloc>().add(ToggleSaveJob(widget.jobId));
    if (widget.onChanged != null) widget.onChanged!();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is JobActionSuccess && state.jobId == widget.jobId) {
          if (mounted) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_isSaved ? "Job saved!" : "Job removed from saved"),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } else if (state is JobError) {
          if (mounted) {
            setState(() {
              _isSaved = !_isSaved; // Revert
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error: ${state.message}")),
            );
          }
        }
      },
      child: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              icon: Icon(
                _isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 32,
                color: _isSaved ? Colors.deepPurple : null,
              ),
              onPressed: _toggleSave,
            ),
    );
  }
}

class ApplyBottomSheet extends StatefulWidget {
  final String jobId;
  const ApplyBottomSheet({super.key, required this.jobId});

  @override
  State<ApplyBottomSheet> createState() => _ApplyBottomSheetState();
}

class _ApplyBottomSheetState extends State<ApplyBottomSheet> {
  PlatformFile? _file;
  bool _loading = false;

  void _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() => _file = result.files.first);
    }
  }

  void _submit() {
    if (_file == null || _file!.path == null) return;
    
    setState(() => _loading = true);
    
    final file = File(_file!.path!);
    context.read<JobBloc>().add(ApplyJob(widget.jobId, file));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is JobActionSuccess && state.jobId == widget.jobId) {
          setState(() => _loading = false);
          Navigator.pop(context, 'applied');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Application submitted successfully!")),
          );
        } else if (state is JobError) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: ${state.message}")),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Submit Application", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            InkWell(
              onTap: _pickFile,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple.withOpacity(0.3), style: BorderStyle.solid),
                  color: Colors.deepPurple.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.upload_file, size: 48, color: Colors.deepPurple),
                    const SizedBox(height: 12),
                    Text(
                      _file?.name ?? "Tap to pick PDF resume",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _file == null ? Colors.grey : Colors.black,
                        fontWeight: _file == null ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _file != null && !_loading ? _submit : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading 
                ? const SizedBox(
                    height: 20, 
                    width: 20, 
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                  ) 
                : const Text("Submit Application"),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
