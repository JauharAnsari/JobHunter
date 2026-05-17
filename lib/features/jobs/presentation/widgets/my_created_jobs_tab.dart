import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/job_model.dart';
import '../../domain/entities/job_enums.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';

class MyCreatedJobsTab extends StatefulWidget {
  const MyCreatedJobsTab({super.key});

  @override
  State<MyCreatedJobsTab> createState() => _MyCreatedJobsTabState();
}

class _MyCreatedJobsTabState extends State<MyCreatedJobsTab> {
  final PagingController<String?, JobModel> _pagingController =
      PagingController(firstPageKey: null);

  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      context.read<JobBloc>().add(FetchCreatedJobs(cursor: pageKey));
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is CreatedJobsLoaded) {
          final isLastPage = state.nextCursor == null;
          if (isLastPage) {
            _pagingController.appendLastPage(state.jobs);
          } else {
            _pagingController.appendPage(state.jobs, state.nextCursor);
          }
        } else if (state is JobError) {
          _pagingController.error = state.message;
        }
      },
      child: PagedListView<String?, JobModel>(
        pagingController: _pagingController,
        padding: const EdgeInsets.all(16),
        builderDelegate: PagedChildBuilderDelegate<JobModel>(
          itemBuilder: (context, job, index) => CreatedJobCard(job: job),
        ),
      ),
    );
  }
}

class CreatedJobCard extends StatelessWidget {
  final JobModel job;
  const CreatedJobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => context.push('/jobs/created-detail/${job.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    job.title ?? "No Title",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  _buildStatusChip(job.status ?? JobStatus.active),
                ],
              ),
              const SizedBox(height: 8),
              Text("Openings: ${job.openings}"),
              const SizedBox(height: 4),
              Text(
                "Created on: ${job.createdAt != null ? DateFormat.yMMMd().format(job.createdAt!) : ''}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(JobStatus status) {
    Color color;
    switch (status) {
      case JobStatus.active:
        color = Colors.green;
        break;
      case JobStatus.closed:
        color = Colors.red;
        break;
      case JobStatus.expired:
        color = Colors.red;
        break;
      case JobStatus.draft:
        color = Colors.grey;
        break;
    }
    return Chip(
      label: Text(status.name.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: color.withOpacity(0.2),
      side: BorderSide(color: color),
    );
  }
}
