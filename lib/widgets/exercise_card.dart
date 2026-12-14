import 'package:flutter/material.dart';
import '../utils/theme.dart';

class ExerciseCard extends StatelessWidget {
  final String exerciseName;
  final String category;
  final String duration;
  final String difficulty;
  final IconData icon;
  final String description;
  final bool isCompleted;
  final VoidCallback? onTap;
  final VoidCallback? onStartPressed;

  const ExerciseCard({
    super.key,
    required this.exerciseName,
    required this.category,
    required this.duration,
    required this.difficulty,
    required this.icon,
    required this.description,
    this.isCompleted = false,
    this.onTap,
    this.onStartPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.withValues(alpha: 0.1)
                      : AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isCompleted ? Colors.green : AppTheme.primaryColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            exerciseName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCompleted)
                          const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildTag(category, AppTheme.secondaryColor),
                        const SizedBox(width: 8),
                        _buildTag(duration, Colors.grey),
                        const SizedBox(width: 8),
                        _buildTag(difficulty,
                            difficulty == 'Easy' ? Colors.green :
                            (difficulty == 'Medium' ? Colors.orange : Colors.red)),
                      ],
                    ),
                  ],
                ),
              ),

              // Start Button
              if (!isCompleted)
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: onStartPressed,
                    icon: const Icon(Icons.play_arrow, color: Colors.white),
                    iconSize: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}