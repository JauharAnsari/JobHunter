import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/job_repository.dart';
import 'job_event.dart';
import 'job_state.dart';

class JobBloc extends Bloc<JobEvent, JobState> {
  final JobRepository repository;

  JobBloc({required this.repository}) : super(JobInitial()) {
    on<FetchRecommendedJobs>((event, emit) async {
      emit(JobLoading());
      try {
        final response = await repository.getRecommendedJobs(cursor: event.cursor);
        emit(RecommendedJobsLoaded(response.list, nextCursor: response.nextCursor));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<FetchSavedJobs>((event, emit) async {
      emit(JobLoading());
      try {
        final response = await repository.getSavedJobs(cursor: event.cursor);
        emit(SavedJobsLoaded(response.list, nextCursor: response.nextCursor));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<FetchAppliedJobs>((event, emit) async {
      emit(JobLoading());
      try {
        final response = await repository.getAppliedJobs(cursor: event.cursor);
        emit(AppliedJobsLoaded(response.list, nextCursor: response.nextCursor));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<FetchCreatedJobs>((event, emit) async {
      emit(JobLoading());
      try {
        final response = await repository.getCreatedJobs(cursor: event.cursor);
        emit(CreatedJobsLoaded(response.list, nextCursor: response.nextCursor));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<FetchOfferedJobs>((event, emit) async {
      emit(JobLoading());
      try {
        final response = await repository.getOfferedJobs(limit: 50, cursor: event.cursor, status: event.status);
        emit(OfferedJobsLoaded(response.offers, nextCursor: response.nextCursor));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<RespondToOffer>((event, emit) async {
      try {
        await repository.respondToOffer(event.offerId, event.status);
        emit(JobActionSuccess("Offer ${event.status} successfully!", jobId: event.offerId));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<ToggleSaveJob>((event, emit) async {
      try {
        final response = await repository.toggleSaveJob(event.jobId);
        emit(JobActionSuccess(response ?? "Success", jobId: event.jobId));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });
    on<CreateJob>((event, emit) async {
      emit(JobLoading());
      try {
        await repository.createJob(event.request);
        emit(JobActionSuccess("Job posted successfully!"));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });

    on<ApplyJob>((event, emit) async {
      try {
        await repository.applyJob(event.jobId, event.file);
        emit(JobActionSuccess("Applied successfully", jobId: event.jobId));
      } catch (e) {
        emit(JobError(e.toString()));
      }
    });
  }
}
