import 'package:flutter/material.dart';
import 'package:health/screens/analytics_screen/analytics_types.dart';
import 'package:health/screens/analytics_screen/widgets/analytics_helpers.dart';
import 'package:health/screens/analytics_screen/widgets/statistics_tab.dart';
import 'package:health/screens/analytics_screen/widgets/summary_tab.dart';
import 'package:health/screens/analytics_screen/widgets/trends_tab.dart';

// import 'analytics_types.dart';
// import 'widgets/analytics_helpers.dart';
// import 'widgets/statistics_tab.dart';
// import 'widgets/summary_tab.dart';
// import 'widgets/trends_tab.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final List<String> _timeRanges = ['Day', 'Week', 'Month', 'Year'];
  String _selectedTimeRange = 'Week';
  DataType _currentDataType = DataType.heartRate;

  final List<DataType> _dataTypeCycle = const [
    DataType.heartRate,
    DataType.bloodPressure,
    DataType.water,
    DataType.bloodSugar,
    DataType.steps,
    DataType.bmi,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Trends'),
            Tab(text: 'Statistics'),
            Tab(text: 'Summary'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              AnalyticsHelpers.iconForDataType(_currentDataType),
              color: AnalyticsHelpers.colorForDataType(_currentDataType),
            ),
            tooltip: AnalyticsHelpers.tooltipForDataType(_currentDataType),
            onPressed: () {
              setState(() {
                final idx = _dataTypeCycle.indexOf(_currentDataType);
                _currentDataType =
                    _dataTypeCycle[(idx + 1) % _dataTypeCycle.length];
              });
            },
          ),
          DropdownButton<String>(
            value: _selectedTimeRange,
            icon: const Icon(Icons.arrow_drop_down),
            underline: Container(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedTimeRange = newValue;
                });
              }
            },
            items: _timeRanges.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(value),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          TrendsTab(type: _currentDataType, timeRange: _selectedTimeRange),
          StatisticsTab(type: _currentDataType, timeRange: _selectedTimeRange),
          SummaryTab(type: _currentDataType, timeRange: _selectedTimeRange),
        ],
      ),
    );
  }
}
