import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/models/job_model.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';
import 'package:go_router/go_router.dart';

class RecommendedJobsTab extends StatefulWidget {
  const RecommendedJobsTab({super.key});

  @override
  State<RecommendedJobsTab> createState() => _RecommendedJobsTabState();
}

class _RecommendedJobsTabState extends State<RecommendedJobsTab> {
  final PagingController<String?, JobModel> _pagingController =
      PagingController(firstPageKey: null);

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      context.read<JobBloc>().add(FetchRecommendedJobs(cursor: pageKey));
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is RecommendedJobsLoaded) {
          final isLastPage = state.nextCursor == null;
          if (isLastPage) {
            _pagingController.appendLastPage(state.jobs);
          } else {
            _pagingController.appendPage(state.jobs, state.nextCursor);
          }
        } else if (state is JobActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), duration: const Duration(seconds: 1)),
          );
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
            itemBuilder: (context, job, index) => JobCard(job: job),
            firstPageErrorIndicatorBuilder: (context) {
              final isPreferenceError = _pagingController.error.toString().contains('preferences');
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isPreferenceError ? Icons.settings_suggest_outlined : Icons.error_outline,
                        size: 64,
                        color: isPreferenceError ? const Color(0xFF6366F1) : Colors.red,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        isPreferenceError 
                          ? "Help us find the right jobs for you by setting your preferences."
                          : _pagingController.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: 200,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => isPreferenceError 
                            ? context.push('/jobs/preferences')
                            : _pagingController.retryLastFailedRequest(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(isPreferenceError ? "Set Preferences" : "Retry"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            newPageErrorIndicatorBuilder: (context) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () => _pagingController.retryLastFailedRequest(),
                  child: const Text("Retry Loading Next Page"),
                ),
              ),
            ),
            noItemsFoundIndicatorBuilder: (context) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Set your preferences to see recommended jobs"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.push('/jobs/preferences'),
                    child: const Text("Set Preferences"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}

class JobCard extends StatefulWidget {
  final JobModel job;
  const JobCard({super.key, required this.job});

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> {
  bool _isSaved = false;

  @override
  Widget build(BuildContext context) {
    final displayJob = widget.job.displayJob;
    final actualJobId = widget.job.actualJobId ?? widget.job.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () async {
          final isSaved = displayJob.isSaved ?? widget.job.isSaved ?? false;
          final result = await context.push('/jobs/detail/$actualJobId', extra: isSaved);
          if (result == 'applied') {
            // Re-fetch to update any UI states if necessary, 
            // though the AppliedJobsTab is the main one needing refresh.
            // But good to keep this tab in sync too if it shows 'Applied' status.
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      displayJob.title ?? "No Title",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
              Text(
                "Creator ID: ${displayJob.creatorId ?? 'Unknown'}", 
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    "${displayJob.location?.city ?? ''}, ${displayJob.location?.state ?? ''}",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    displayJob.createdAt != null
                        ? DateFormat.yMMMd().format(displayJob.createdAt!)
                        : "",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                displayJob.description ?? "No Description",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
