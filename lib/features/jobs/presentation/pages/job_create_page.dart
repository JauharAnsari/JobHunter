import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/job_enums.dart';
import '../../data/models/job_create_request.dart';
import '../../data/models/location_model.dart';
import '../../data/models/salary_model.dart';
import '../bloc/job_bloc.dart';
import '../bloc/job_event.dart';
import '../bloc/job_state.dart';

class JobCreatePage extends StatefulWidget {
  final VoidCallback? onSuccess;
  const JobCreatePage({super.key, this.onSuccess});

  @override
  State<JobCreatePage> createState() => _JobCreatePageState();
}

class _JobCreatePageState extends State<JobCreatePage> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _industryController = TextEditingController();
  final _roleCategoryController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  final _openingsController = TextEditingController(text: "1");

  final _requirementsController = TextEditingController();
  final _responsibilitiesController = TextEditingController();
  final _skillsController = TextEditingController();

  List<String> _requirements = [];
  List<String> _responsibilities = [];
  List<String> _skills = [];

  ExperienceLevel _experienceLevel = ExperienceLevel.fresher;
  JobVisibility _visibility = JobVisibility.public;
  ApplicationType _applicationType = ApplicationType.public_apply;
  JobStatus _status = JobStatus.active;
  DateTime? _deadline;

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is JobActionSuccess && state.message == "Job posted successfully!") {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          context.read<JobBloc>().add(FetchCreatedJobs());
          if (widget.onSuccess != null) {
            widget.onSuccess!();
          } else {
            if (Navigator.canPop(context)) Navigator.pop(context);
          }
        } else if (state is JobError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: "Title*", hintText: "e.g. Senior Flutter Developer"),
                  validator: (v) => v?.trim().isEmpty ?? true ? "Job title is required" : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: "Description*", hintText: "Describe the role..."),
                  maxLines: 4,
                  validator: (v) => v?.trim().isEmpty ?? true ? "Job description is required" : null,
                ),
                const SizedBox(height: 16),
                _buildChipInput("Requirements", _requirements, _requirementsController, (val) => setState(() => _requirements.add(val)), (val) => setState(() => _requirements.remove(val))),
                _buildChipInput("Responsibilities", _responsibilities, _responsibilitiesController, (val) => setState(() => _responsibilities.add(val)), (val) => setState(() => _responsibilities.remove(val))),
                _buildChipInput("Skills", _skills, _skillsController, (val) => setState(() => _skills.add(val)), (val) => setState(() => _skills.remove(val))),
                const SizedBox(height: 16),
                TextFormField(controller: _industryController, decoration: const InputDecoration(labelText: "Industry", hintText: "e.g. Media & Entertainment")),
                TextFormField(controller: _roleCategoryController, decoration: const InputDecoration(labelText: "Role Category", hintText: "e.g. Technical")),
                const SizedBox(height: 16),
                const Text("Location", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _countryController, decoration: const InputDecoration(labelText: "Country"))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _stateController, decoration: const InputDecoration(labelText: "State"))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _cityController, decoration: const InputDecoration(labelText: "City"))),
                  ],
                ),
                const SizedBox(height: 16),
                const Text("Salary (INR)", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _minSalaryController, decoration: const InputDecoration(labelText: "Min"), keyboardType: TextInputType.number)),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _maxSalaryController, decoration: const InputDecoration(labelText: "Max"), keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(controller: _openingsController, decoration: const InputDecoration(labelText: "Openings"), keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                DropdownButtonFormField<ExperienceLevel>(
                  value: _experienceLevel,
                  decoration: const InputDecoration(labelText: "Experience Level"),
                  items: ExperienceLevel.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name.toUpperCase()))).toList(),
                  onChanged: (v) => setState(() => _experienceLevel = v!),
                ),
                DropdownButtonFormField<JobVisibility>(
                  value: _visibility,
                  decoration: const InputDecoration(labelText: "Visibility"),
                  items: JobVisibility.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name.toUpperCase()))).toList(),
                  onChanged: (v) => setState(() => _visibility = v!),
                ),
                DropdownButtonFormField<ApplicationType>(
                  value: _applicationType,
                  decoration: const InputDecoration(labelText: "Application Type"),
                  items: ApplicationType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name.toUpperCase()))).toList(),
                  onChanged: (v) => setState(() => _applicationType = v!),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(_deadline == null ? "Select Application Deadline" : "Deadline: ${DateFormat.yMMMd().format(_deadline!)}"),
                  subtitle: _deadline != null && _deadline!.isBefore(DateTime.now()) ? const Text("Must be a future date", style: TextStyle(color: Colors.red)) : null,
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context, 
                      initialDate: DateTime.now().add(const Duration(days: 1)), 
                      firstDate: DateTime.now(), 
                      lastDate: DateTime.now().add(const Duration(days: 365))
                    );
                    if (picked != null) setState(() => _deadline = picked);
                  },
                ),
                const SizedBox(height: 32),
                BlocBuilder<JobBloc, JobState>(
                  builder: (context, state) {
                    final isLoading = state is JobLoading;
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 56)),
                      onPressed: isLoading ? null : _submit,
                      child: isLoading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text("Post Job", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      );
  }

  Widget _buildChipInput(String label, List<String> items, TextEditingController controller, Function(String) onAdd, Function(String) onRemove) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Wrap(
              spacing: 8,
              children: items.map((e) => Chip(
                label: Text(e), 
                onDeleted: () => onRemove(e),
                deleteIcon: const Icon(Icons.close, size: 16),
              )).toList(),
            ),
          ),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Add $label (comma separated)...",
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.deepPurple),
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  final parts = controller.text.split(',');
                  for (var p in parts) {
                    if (p.trim().isNotEmpty && !items.contains(p.trim())) onAdd(p.trim());
                  }
                  controller.clear();
                }
              },
            ),
          ),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              final parts = v.split(',');
              for (var p in parts) {
                if (p.trim().isNotEmpty && !items.contains(p.trim())) onAdd(p.trim());
              }
              controller.clear();
            }
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Add any lingering text in the chip inputs
      void processLingeringText(TextEditingController ctrl, List<String> list) {
        if (ctrl.text.trim().isNotEmpty) {
          final parts = ctrl.text.split(',');
          for (var p in parts) {
            if (p.trim().isNotEmpty && !list.contains(p.trim())) list.add(p.trim());
          }
          ctrl.clear();
        }
      }
      
      setState(() {
        processLingeringText(_requirementsController, _requirements);
        processLingeringText(_responsibilitiesController, _responsibilities);
        processLingeringText(_skillsController, _skills);
      });

      final minSalary = int.tryParse(_minSalaryController.text) ?? 0;
      final maxSalary = int.tryParse(_maxSalaryController.text) ?? 0;
      
      if (minSalary > 0 && maxSalary > 0 && minSalary > maxSalary) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Minimum salary cannot be greater than maximum salary")));
        return;
      }

      if (_deadline != null && _deadline!.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Application deadline must be a future date")));
        return;
      }

      final request = JobCreateRequest(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        requirements: _requirements.isNotEmpty ? _requirements : null,
        responsibilities: _responsibilities.isNotEmpty ? _responsibilities : null,
        skills: _skills.isNotEmpty ? _skills : null,
        industry: _industryController.text.isNotEmpty ? _industryController.text.trim() : null,
        roleCategory: _roleCategoryController.text.isNotEmpty ? _roleCategoryController.text.trim() : null,
        location: (_countryController.text.isNotEmpty || _stateController.text.isNotEmpty || _cityController.text.isNotEmpty)
            ? LocationModel(country: _countryController.text, state: _stateController.text, city: _cityController.text)
            : null,
        salary: (minSalary > 0 || maxSalary > 0)
            ? SalaryModel(min: minSalary.toDouble(), max: maxSalary.toDouble(), currency: "INR")
            : null,
        openings: int.tryParse(_openingsController.text) ?? 1,
        experienceLevel: _experienceLevel,
        visibility: _visibility,
        applicationType: _applicationType,
        applicationDeadline: _deadline,
        status: _status,
      );
      
      context.read<JobBloc>().add(CreateJob(request));
    }
  }
}
