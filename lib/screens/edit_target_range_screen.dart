import 'package:flutter/material.dart';
import 'package:health/widgets/sound_buttons.dart';

class EditTargetRangeScreen extends StatelessWidget {
  const EditTargetRangeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F6),
        elevation: 0,
        leading: SoundIconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Target Range',
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'unit:mmol/L',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTargetCard(
              icon: Icons.star,
              iconColor: Colors.amber,
              title: 'Default',
              subtitle: 'For all unspecified conditions',
              onEdit: () {},
            ),
            const SizedBox(height: 16),
            _buildTargetCard(
              icon: Icons.fitness_center,
              iconColor: Colors.grey[600]!,
              title: 'Before workout',
              subtitle: null,
              onEdit: () {},
            ),
            const SizedBox(height: 16),
            _buildTargetCard(
              icon: Icons.restaurant,
              iconColor: Colors.orange,
              title: 'Before eating',
              subtitle: null,
              onEdit: () {},
            ),
            const SizedBox(height: 16),
            _buildTargetCard(
              icon: Icons.access_time,
              iconColor: Colors.red,
              title: 'During fasting',
              subtitle: null,
              onEdit: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onEdit,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ),
                SoundIconButton(
                  icon: Icon(
                    Icons.edit,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                  onPressed: onEdit,
                ),
              ],
            ),

            // Subtitle if provided
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Range indicators
            Row(
              children: [
                Expanded(
                  child: _buildRangeItem(
                    color: const Color(0xFF3B82F6),
                    label: 'Low',
                    range: '<4.0',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildRangeItem(
                    color: const Color(0xFF10B981),
                    label: 'Normal',
                    range: '4.0~5.5',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildRangeItem(
                    color: const Color(0xFFF59E0B),
                    label: 'Pre-diabetes',
                    range: '5.5~7.0',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildRangeItem(
                    color: const Color(0xFFEF4444),
                    label: 'Diabetes',
                    range: '≥7.0',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeItem({
    required Color color,
    required String label,
    required String range,
  }) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                range,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
