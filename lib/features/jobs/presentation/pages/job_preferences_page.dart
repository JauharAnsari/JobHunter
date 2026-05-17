import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/preferences_bloc.dart';
import '../../data/models/preference_model.dart';
import '../../data/models/salary_model.dart';
import '../../data/models/location_model.dart';

class JobPreferencesPage extends StatefulWidget {
  const JobPreferencesPage({super.key});

  @override
  State<JobPreferencesPage> createState() => _JobPreferencesPageState();
}

class _JobPreferencesPageState extends State<JobPreferencesPage> {
  final List<String> _selectedRoles = [];
  final List<String> _selectedIndustries = [];
  final List<String> _selectedExpLevels = [];
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _minSalaryController = TextEditingController();
  final TextEditingController _maxSalaryController = TextEditingController();

  final List<String> _availableRoles = [
    'Developer', 'Designer', 'Manager', 'Actor', 'Director', 'Editor', 'Writer', 'Producer'
  ];

  final List<String> _availableIndustries = [
    'IT', 'Film', 'Animation', 'VFX', 'Healthcare', 'Education'
  ];

  final List<String> _availableExpLevels = [
    'Entry', 'Junior', 'Mid', 'Senior', 'Lead'
  ];

  @override
  void initState() {
    super.initState();
    print("🚀 Preferences Screen Initializing...");
    context.read<PreferencesBloc>().add(LoadPreferences());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Job Preferences', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: BlocConsumer<PreferencesBloc, PreferencesState>(
        listener: (context, state) {
          if (state is PreferencesLoaded) {
            print("✅ Preferences Loaded Successfully");
            setState(() {
              _selectedRoles.clear();
              _selectedRoles.addAll(state.preferences.preferredRoles ?? []);
              _selectedIndustries.clear();
              _selectedIndustries.addAll(state.preferences.industries ?? []);
              if (state.preferences.preferredLocations?.isNotEmpty ?? false) {
                _cityController.text = state.preferences.preferredLocations!.first.city ?? '';
              }
              _minSalaryController.text = state.preferences.expectedSalary?.min?.toString() ?? '';
              _maxSalaryController.text = state.preferences.expectedSalary?.max?.toString() ?? '';
            });
          }
          if (state is PreferencesError) {
            print("❌ Preferences Error: ${state.message}");
          }
          if (state is PreferencesUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved!'), backgroundColor: Colors.green));
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          // Even if it's loading, we show the form so the user isn't stuck.
          bool isLoading = state is PreferencesLoading;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('What roles are you looking for?'),
                    _buildChipSelect(_availableRoles, _selectedRoles),
                    const SizedBox(height: 25),
                    
                    _buildSectionTitle('Industries'),
                    _buildChipSelect(_availableIndustries, _selectedIndustries),
                    const SizedBox(height: 25),

                    _buildSectionTitle('Experience Levels'),
                    _buildChipSelect(_availableExpLevels, _selectedExpLevels),
                    const SizedBox(height: 25),

                    _buildSectionTitle('City'),
                    _buildTextField(_cityController, 'e.g. Mumbai', Icons.location_on),
                    const SizedBox(height: 25),

                    _buildSectionTitle('Monthly Salary'),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_minSalaryController, 'Min', Icons.money, isNumber: true)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildTextField(_maxSalaryController, 'Max', Icons.money, isNumber: true)),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : () => _savePreferences(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Save Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildChipSelect(List<String> options, List<String> selected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return FilterChip(
          label: Text(option),
          selected: isSelected,
          onSelected: (val) {
            setState(() {
              val ? selected.add(option) : selected.remove(option);
            });
          },
          backgroundColor: const Color(0xFF1E2130),
          selectedColor: const Color(0xFF6366F1).withOpacity(0.3),
          checkmarkColor: const Color(0xFF6366F1),
          labelStyle: TextStyle(color: isSelected ? const Color(0xFF6366F1) : Colors.white60, fontSize: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isSelected ? const Color(0xFF6366F1) : Colors.transparent)),
        );
      }).toList(),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF1E2130), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.white38, size: 18),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  void _savePreferences(BuildContext context) {
    print("💾 Saving Preferences...");
    final prefs = PreferenceModel(
      preferredRoles: _selectedRoles,
      industries: _selectedIndustries,
      experienceLevels: _selectedExpLevels,
      preferredLocations: [LocationModel(city: _cityController.text)],
      expectedSalary: SalaryModel(
        min: double.tryParse(_minSalaryController.text),
        max: double.tryParse(_maxSalaryController.text),
        currency: 'INR'
      ),
    );
    print("📤 Sending to server: ${prefs.toJson()}");
    context.read<PreferencesBloc>().add(UpdatePreferences(prefs));
  }
}
