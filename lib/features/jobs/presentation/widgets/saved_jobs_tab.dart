import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/job_model.dart';
import '../../domain/entities/job_enums.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';

class SavedJobsTab extends StatefulWidget {
  const SavedJobsTab({super.key});

  @override
  State<SavedJobsTab> createState() => _SavedJobsTabState();
}

class _SavedJobsTabState extends State<SavedJobsTab> with AutomaticKeepAliveClientMixin {
  final PagingController<String?, JobModel> _pagingController =
      PagingController(firstPageKey: null);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      context.read<JobBloc>().add(FetchSavedJobs(cursor: pageKey));
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is SavedJobsLoaded) {
          final validJobs = state.jobs.where((j) => j.displayJob.title != null).toList();
          final isLastPage = state.nextCursor == null;
          if (isLastPage) {
            _pagingController.appendLastPage(validJobs);
          } else {
            _pagingController.appendPage(validJobs, state.nextCursor);
          }
        } else if (state is JobError) {
          _pagingController.error = state.message;
        }
      },
      child: RefreshIndicator(
        onRefresh: () => Future.sync(() => _pagingController.refresh()),
        child: PagedListView<String?, JobModel>(
          pagingController: _pagingController,
          padding: const EdgeInsets.all(16),
          builderDelegate: PagedChildBuilderDelegate<JobModel>(
            itemBuilder: (context, job, index) => SavedJobCard(
              job: job,
              onUnsave: () {
                final items = _pagingController.itemList;
                if (items != null) {
                  items.removeAt(index);
                  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                  _pagingController.notifyListeners();
                }
              },
              onPopResult: (result) {
                if (result == true) {
                  _pagingController.refresh();
                }
              },
            ),
            noItemsFoundIndicatorBuilder: (context) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_border, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text("No saved jobs yet", style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            ),
            firstPageErrorIndicatorBuilder: (context) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Something went wrong"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _pagingController.refresh(),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SavedJobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onUnsave;
  final Function(dynamic)? onPopResult;
  const SavedJobCard({super.key, required this.job, required this.onUnsave, this.onPopResult});

  String _getRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return "";
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 0) return "${difference.inDays} days ago";
    if (difference.inHours > 0) return "${difference.inHours} hours ago";
    if (difference.inMinutes > 0) return "${difference.inMinutes} minutes ago";
    return "just now";
  }

  @override
  Widget build(BuildContext context) {
    final displayJob = job.displayJob;
    final isExpired = displayJob.status == JobStatus.expired || (displayJob.applicationDeadline?.isBefore(DateTime.now()) ?? false);
    final canApply = displayJob.status == JobStatus.active && displayJob.applicationType == ApplicationType.public_apply;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () async {
          final result = await context.push('/jobs/detail/${job.actualJobId}', extra: true);
          if (onPopResult != null) onPopResult!(result);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayJob.title ?? "No Title",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.creatorName ?? "Company Name",
                          style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.bookmark, color: Colors.deepPurple),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      context.read<JobBloc>().add(ToggleSaveJob(job.actualJobId ?? ""));
                      onUnsave();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Job removed from saved")),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    "${displayJob.location?.city ?? ""}, ${displayJob.location?.state ?? ""}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    _getRelativeTime(displayJob.createdAt ?? job.createdAt),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              if (isExpired) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text("Expired", style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      context.read<JobBloc>().add(ToggleSaveJob(job.actualJobId ?? ""));
                      onUnsave();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Job removed from saved")),
                      );
                    },
                    child: const Text("Remove", style: TextStyle(color: Colors.red)),
                  ),
                  if (canApply) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        final result = await context.push('/jobs/detail/${job.actualJobId}', extra: true);
                        if (onPopResult != null) onPopResult!(result);
                      },
                      child: const Text("Apply"),
                    ),
                  ],
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
