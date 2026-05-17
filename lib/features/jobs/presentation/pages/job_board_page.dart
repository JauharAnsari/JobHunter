import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';
import '../widgets/recommended_jobs_tab.dart';
import '../widgets/jobs_offered_tab.dart';
import '../widgets/saved_jobs_tab.dart';
import '../widgets/applied_jobs_tab.dart';
import '../widgets/my_created_jobs_tab.dart';
import 'job_create_page.dart';

class JobBoardPage extends StatefulWidget {
  const JobBoardPage({super.key});

  @override
  State<JobBoardPage> createState() => _JobBoardPageState();
}

class _JobBoardPageState extends State<JobBoardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _hasCreatedJobs = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _checkCreatedJobs();
  }

  void _checkCreatedJobs() {
    context.read<JobBloc>().add(FetchCreatedJobs());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is CreatedJobsLoaded) {
          if (state.jobs.isNotEmpty && !_hasCreatedJobs) {
            setState(() {
              _hasCreatedJobs = true;
              _tabController = TabController(length: 6, vsync: this);
            });
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Jobs"),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune),
              onPressed: () => context.push('/jobs/preferences'),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(text: "Recommended"),
              const Tab(text: "Offers"),
              const Tab(text: "Saved"),
              const Tab(text: "Applied"),
              if (_hasCreatedJobs) const Tab(text: "My Jobs"),
              const Tab(text: "+ Post a Job"),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            const RecommendedJobsTab(),
            const JobsOfferedTab(),
            const SavedJobsTab(),
            const AppliedJobsTab(),
            if (_hasCreatedJobs) const MyCreatedJobsTab(),
            JobCreatePage(
              onSuccess: () {
                if (mounted) {
                  _tabController.animateTo(0); // Go to recommended or first tab
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
