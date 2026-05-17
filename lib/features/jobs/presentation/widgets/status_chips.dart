import 'package:flutter/material.dart';
import '../../domain/entities/job_enums.dart';

class JobStatusChip extends StatelessWidget {
  final JobStatus status;
  const JobStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case JobStatus.active:
        color = Colors.green;
        break;
      case JobStatus.closed:
      case JobStatus.expired:
        color = Colors.red;
        break;
      case JobStatus.draft:
        color = Colors.grey;
        break;
    }
    return _BaseChip(label: status.name.toUpperCase(), color: color);
  }
}

class ApplicationStatusChip extends StatelessWidget {
  final ApplicationStatus status;
  const ApplicationStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case ApplicationStatus.accepted:
      case ApplicationStatus.shortlisted:
        color = Colors.green;
        break;
      case ApplicationStatus.reviewing:
        color = Colors.amber;
        break;
      case ApplicationStatus.rejected:
      case ApplicationStatus.withdrawn:
        color = Colors.red;
        break;
      case ApplicationStatus.applied:
        color = Colors.grey;
        break;
    }
    return _BaseChip(label: status.name.toUpperCase(), color: color);
  }
}

class OfferStatusChip extends StatelessWidget {
  final OfferStatus status;
  const OfferStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case OfferStatus.accepted:
        color = Colors.green;
        break;
      case OfferStatus.pending:
        color = Colors.amber;
        break;
      case OfferStatus.declined:
      case OfferStatus.withdrawn:
        color = Colors.red;
        break;
    }
    return _BaseChip(label: status.name.toUpperCase(), color: color);
  }
}

class _BaseChip extends StatelessWidget {
  final String label;
  final Color color;
  const _BaseChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: color.withOpacity(0.2),
      side: BorderSide(color: color),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
