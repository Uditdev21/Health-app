import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health/main.dart';
import 'package:health/models/water_intake.dart';
import 'package:intl/intl.dart';

class WaterDetailedHistoryScreen extends StatelessWidget {
  const WaterDetailedHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7DC383), // Light green at top
              Color(0xFFF8FAF9), // Light white at bottom
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: Column(
          children: [
            // Custom Header
            Container(
              color: Colors.transparent,
              child: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Water History',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.water_drop, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Content
            Expanded(
              child: Container(
                color: Colors.transparent,
                child: Consumer<WaterIntakeProvider>(
                  builder: (context, waterProvider, child) {
                    final intakes = waterProvider.records;

                    if (intakes.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.water_drop_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No water intake records',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Start tracking your water intake',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Group intakes by date
                    final groupedIntakes = _groupRecordsByDate(intakes);

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: groupedIntakes.length,
                      itemBuilder: (context, index) {
                        final date = groupedIntakes.keys.elementAt(index);
                        final dayIntakes = groupedIntakes[date]!;

                        return _buildDateGroup(
                            context, date, dayIntakes, waterProvider);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(WaterIntakeProvider waterProvider) {
    final totalIntake = waterProvider.records
        .fold<double>(0, (sum, record) => sum + record.amountInML);
    final averageDaily = waterProvider.records.isNotEmpty
        ? totalIntake / _getUniqueDays(waterProvider.records)
        : 0;

    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Total Records',
                      '${waterProvider.records.length}',
                      Icons.format_list_numbered,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Total Intake',
                      '${(totalIntake / 1000).toStringAsFixed(1)}L',
                      Icons.water_drop,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Daily Average',
                      '${(averageDaily / 1000).toStringAsFixed(1)}L',
                      Icons.trending_up,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xFF48BB78),
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF718096),
          ),
        ),
      ],
    );
  }

  Widget _buildDateGroup(BuildContext context, String date,
      List<WaterIntake> records, WaterIntakeProvider waterProvider) {
    final dayTotal =
        records.fold<double>(0, (sum, record) => sum + record.amountInML);
    final goalCompletion =
        (dayTotal / waterProvider.dailyGoal * 100).clamp(0, 100);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            // Date Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF48BB78).withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      date,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(dayTotal / 1000).toStringAsFixed(1)}L',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF48BB78),
                        ),
                      ),
                      Text(
                        '${goalCompletion.toInt()}% of goal',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Records List
            ...records.map((record) => _buildRecordItem(record)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordItem(WaterIntake record) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getDrinkTypeColor(record.drinkType).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getDrinkTypeIcon(record.drinkType),
              color: _getDrinkTypeColor(record.drinkType),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.drinkTypeDisplayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                  ),
                ),
                if (record.notes != null) ...[
                  Text(
                    record.notes!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                record.formattedAmount,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              Text(
                record.formattedTime,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.water_drop_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Water Records Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your water intake to see history here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<WaterIntake>> _groupRecordsByDate(
      List<WaterIntake> records) {
    final Map<String, List<WaterIntake>> grouped = {};

    for (var record in records) {
      final dateKey = DateFormat('EEEE, MMM d, yyyy').format(record.timestamp);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(record);
    }

    // Sort by date (newest first)
    final sortedEntries = grouped.entries.toList()
      ..sort(
          (a, b) => b.value.first.timestamp.compareTo(a.value.first.timestamp));

    return Map.fromEntries(sortedEntries);
  }

  int _getUniqueDays(List<WaterIntake> records) {
    final uniqueDates = records
        .map((record) => DateFormat('yyyy-MM-dd').format(record.timestamp))
        .toSet();
    return uniqueDates.length;
  }

  Color _getDrinkTypeColor(DrinkType type) {
    switch (type) {
      case DrinkType.water:
        return const Color(0xFF48BB78);
      case DrinkType.tea:
        return const Color(0xFF8B4513);
      case DrinkType.coffee:
        return const Color(0xFF6F4E37);
      case DrinkType.juice:
        return const Color(0xFFFF8C00);
      case DrinkType.soda:
        return const Color(0xFFFF6347);
      case DrinkType.sports:
        return const Color(0xFF1E90FF);
      case DrinkType.other:
        return const Color(0xFF9370DB);
    }
  }

  IconData _getDrinkTypeIcon(DrinkType type) {
    switch (type) {
      case DrinkType.water:
        return Icons.water_drop;
      case DrinkType.tea:
        return Icons.local_cafe;
      case DrinkType.coffee:
        return Icons.coffee;
      case DrinkType.juice:
        return Icons.local_drink;
      case DrinkType.soda:
        return Icons.local_bar;
      case DrinkType.sports:
        return Icons.sports_bar;
      case DrinkType.other:
        return Icons.local_drink;
    }
  }
}
