import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/workout_service.dart';
import '../../data/models/workout_model.dart';

class WorkoutLibraryPage extends ConsumerStatefulWidget {
  const WorkoutLibraryPage({super.key});

  @override
  ConsumerState<WorkoutLibraryPage> createState() => _WorkoutLibraryPageState();
}

class _WorkoutLibraryPageState extends ConsumerState<WorkoutLibraryPage> {
  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use real Firebase data instead of mock data
    final workoutsAsync = ref.watch(workoutsStreamProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Library'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: workoutsAsync.when(
        data: (allWorkouts) {
          // Apply filters to real Firebase data
          List<WorkoutModel> filteredWorkouts = allWorkouts;
          
          if (_searchQuery.isNotEmpty) {
            filteredWorkouts = filteredWorkouts.where((workout) {
              final titleMatch = workout.title.toLowerCase().contains(_searchQuery.toLowerCase());
              final descMatch = workout.description.toLowerCase().contains(_searchQuery.toLowerCase());
              final categoryMatch = workout.category.toLowerCase().contains(_searchQuery.toLowerCase());
              return titleMatch || descMatch || categoryMatch;
            }).toList();
          }
          
          if (_selectedCategory != 'All') {
            filteredWorkouts = filteredWorkouts.where((workout) => 
                workout.category == _selectedCategory).toList();
          }
          
          if (_selectedDifficulty != 'All') {
            filteredWorkouts = filteredWorkouts.where((workout) => 
                workout.difficulty == _selectedDifficulty).toList();
          }

          return _buildWorkoutLibraryContent(context, filteredWorkouts, allWorkouts);
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading workouts from database...'),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading workouts: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(workoutsStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutLibraryContent(BuildContext context, List<WorkoutModel> filteredWorkouts, List<WorkoutModel> allWorkouts) {
    // Extract unique categories from all workouts
    final categories = allWorkouts.map((w) => w.category).toSet().toList();
    
    return Column(
      children: [
        _buildSearchAndFilters(categories),
        Expanded(
          child: _buildWorkoutList(filteredWorkouts),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(List<String> categories) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search workouts...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchhomefit-app-95164 = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          
          const SizedBox(height: 16),
          
          // Filter Chips
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Category', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    _buildCategoryDropdown(['All', ...categories]),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Difficulty', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    _buildDifficultyDropdown(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(List<String> categories) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          isExpanded: true,
          onChanged: (value) {
            setState(() {
              _selectedCategory = value!;
            });
          },
          items: categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDifficultyDropdown() {
    final difficulties = ['All', 'beginner', 'intermediate', 'advanced'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedDifficulty,
          isExpanded: true,
          onChanged: (value) {
            setState(() {
              _selectedDifficulty = value!;
            });
          },
          items: difficulties.map((difficulty) {
            return DropdownMenuItem(
              value: difficulty,
              child: Text(difficulty.capitalize()),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildWorkoutList(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No workouts found'),
            Text('Try adjusting your search or filters'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return _buildWorkoutCard(workout);
      },
    );
  }

  Widget _buildWorkoutCard(WorkoutModel workout) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.push('/workouts/${workout.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 200,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: workout.imageUrl ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.fitness_center, size: 48, color: Colors.grey[600]),
                        const SizedBox(height: 8),
                        Text(
                          'Image not available',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Category
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          workout.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(workout.category),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          workout.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    workout.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Stats Row
                  Row(
                    children: [
                      _buildStatChip(Icons.timer, '${workout.duration} min'),
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.trending_up, workout.difficulty.capitalize()),
                      const SizedBox(width: 8),
                      _buildStatChip(Icons.fitness_center, '${workout.exercises.length} exercises'),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Target Muscles
                  if (workout.targetMuscles.isNotEmpty) ...[
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: workout.targetMuscles.take(3).map((muscle) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            muscle.capitalize(),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[700],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'hiit':
        return Colors.red;
      case 'strength':
        return Colors.blue;
      case 'yoga':
        return Colors.purple;
      case 'cardio':
        return Colors.orange;
      case 'flexibility':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
