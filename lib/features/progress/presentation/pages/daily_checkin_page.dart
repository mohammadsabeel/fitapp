import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/progress_service.dart';
import '../../data/models/progress_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class DailyCheckInPage extends ConsumerStatefulWidget {
  const DailyCheckInPage({super.key});

  @override
  ConsumerState<DailyCheckInPage> createState() => _DailyCheckInPageState();
}

class _DailyCheckInPageState extends ConsumerState<DailyCheckInPage> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedMood = 'neutral';
  double _energyLevel = 5.0;
  double _sleepHours = 8.0;
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _moods = [
    {
      'value': 'happy',
      'icon': Icons.sentiment_very_satisfied,
      'color': Colors.green,
    },
    {'value': 'motivated', 'icon': Icons.fitness_center, 'color': Colors.blue},
    {
      'value': 'neutral',
      'icon': Icons.sentiment_neutral,
      'color': Colors.orange,
    },
    {
      'value': 'tired',
      'icon': Icons.sentiment_dissatisfied,
      'color': Colors.red,
    },
    {
      'value': 'stressed',
      'icon': Icons.sentiment_very_dissatisfied,
      'color': Colors.purple,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadTodayCheckIn();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadTodayCheckIn() async {
    final user = ref.read(authProvider).value?.user;
    if (user != null) {
      final todayCheckIn = await ref
          .read(progressServiceProvider)
          .getTodayCheckIn(user.id);
      if (todayCheckIn != null && mounted) {
        setState(() {
          _selectedMood = todayCheckIn.mood;
          _energyLevel = todayCheckIn.energyLevel.toDouble();
          _sleepHours = todayCheckIn.sleepHours.toDouble();
          _weightController.text = todayCheckIn.weight?.toString() ?? '';
          _notesController.text = todayCheckIn.notes ?? '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Check-In'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: authState.when(
        data: (state) {
          if (state.user == null) {
            return const Center(child: Text('Please log in to continue'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildMoodSelector(),
                  const SizedBox(height: 24),
                  _buildEnergyLevelSlider(),
                  const SizedBox(height: 24),
                  _buildSleepHoursSlider(),
                  const SizedBox(height: 24),
                  _buildWeightInput(),
                  const SizedBox(height: 24),
                  _buildNotesInput(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(state.user!.id),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.today, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            'How are you feeling today?',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your daily progress and mood',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mood',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _moods.map((mood) => _buildMoodOption(mood)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMoodOption(Map<String, dynamic> mood) {
    final isSelected = _selectedMood == mood['value'];
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMood = mood['value'];
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? mood['color'].withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? mood['color'] : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mood['icon'],
              size: 32,
              color: isSelected ? mood['color'] : Colors.grey,
            ),
            const SizedBox(height: 4),
            Text(
              mood['value'].toString().capitalize(),
              style: TextStyle(
                color: isSelected ? mood['color'] : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnergyLevelSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Energy Level',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Low'),
                  Text(
                    '${_energyLevel.round()}/10',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text('High'),
                ],
              ),
              Slider(
                value: _energyLevel,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (value) {
                  setState(() {
                    _energyLevel = value;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSleepHoursSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sleep Hours',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('4h'),
                  Text(
                    '${_sleepHours.toStringAsFixed(1)} hours',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text('12h'),
                ],
              ),
              Slider(
                value: _sleepHours,
                min: 4,
                max: 12,
                divisions: 16,
                onChanged: (value) {
                  setState(() {
                    _sleepHours = value;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeightInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weight (optional)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter your weight (kg)',
            prefixIcon: const Icon(Icons.monitor_weight),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value != null && value.isNotEmpty) {
              final weight = double.tryParse(value);
              if (weight == null || weight <= 0 || weight > 300) {
                return 'Please enter a valid weight';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildNotesInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notes (optional)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'How was your day? Any thoughts or feelings?',
            prefixIcon: const Icon(Icons.note),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(String userId) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : () => _submitCheckIn(userId),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSubmitting
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'Save Check-In',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  void _submitCheckIn(String userId) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final checkIn = CheckInModel(
        id: '',
        userId: userId,
        date: DateTime.now(),
        weight: _weightController.text.isNotEmpty
            ? double.tryParse(_weightController.text)
            : null,
        mood: _selectedMood,
        energyLevel: _energyLevel.round(),
        sleepHours: _sleepHours.round(),
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        completedWorkouts: [], // This would be populated from workout tracking
      );

      await ref.read(progressServiceProvider).logCheckIn(checkIn);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check-in saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving check-in: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
