import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/theme.dart';
import '../../../../core/utils/helpers.dart';
import '../bloc/admin_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminProvider>().loadAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              AppHelpers.showSnackBar(context, 'Export coming soon');
            },
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final analytics = provider.analytics;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                const Text(
                  'Overview',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                _ReportCard(
                  title: 'Total Orders',
                  value: '${analytics['totalOrders'] ?? 0}',
                  icon: Icons.shopping_bag,
                  color: AppTheme.primaryColor,
                ),
                _ReportCard(
                  title: 'Completed Orders',
                  value: '${analytics['completedOrders'] ?? 0}',
                  icon: Icons.check_circle,
                  color: AppTheme.success,
                ),
                _ReportCard(
                  title: 'Delayed Orders',
                  value: '${analytics['delayedOrders'] ?? 0}',
                  icon: Icons.warning_amber,
                  color: AppTheme.error,
                ),
                _ReportCard(
                  title: 'Completion Rate',
                  value: '${((analytics['completionRate'] as double? ?? 0) * 100).toStringAsFixed(1)}%',
                  icon: Icons.trending_up,
                  color: AppTheme.info,
                ),
                _ReportCard(
                  title: 'Avg. Delivery Time',
                  value: '${(analytics['avgDeliveryDays'] as double? ?? 0).toStringAsFixed(1)} days',
                  icon: Icons.schedule,
                  color: AppTheme.warning,
                ),
                const SizedBox(height: 24),

                // Monthly Orders Chart placeholder
                const Text(
                  'Monthly Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 200,
                          child: _SimpleBarChart(
                            data: (analytics['monthlyOrders'] as List<dynamic>?)
                                    ?.map((e) => (e as int).toDouble())
                                    .toList() ??
                                [],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov']
                              .map((m) => Text(
                                    m,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[500],
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Stage Distribution
                const Text(
                  'Stage Distribution',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (analytics['stageDistribution'] != null)
                          ...(analytics['stageDistribution']
                                  as Map<String, dynamic>)
                              .entries
                              .map((e) => _DistributionRow(
                                    label: e.key,
                                    value: e.value as int,
                                    total: (analytics['stageDistribution']
                                            as Map<String, dynamic>)
                                        .values
                                        .fold(0, (a, b) => a + (b as int)),
                                  )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Export options
                const Text(
                  'Export Reports',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                _ExportButton(
                  icon: Icons.picture_as_pdf,
                  title: 'Production Report (PDF)',
                  onTap: () =>
                      AppHelpers.showSnackBar(context, 'PDF export coming soon'),
                ),
                _ExportButton(
                  icon: Icons.table_chart,
                  title: 'Order Data (CSV)',
                  onTap: () =>
                      AppHelpers.showSnackBar(context, 'CSV export coming soon'),
                ),
                _ExportButton(
                  icon: Icons.analytics,
                  title: 'Analytics Summary',
                  onTap: () =>
                      AppHelpers.showSnackBar(context, 'Export coming soon'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  final String label;
  final int value;
  final int total;

  const _DistributionRow({
    required this.label,
    required this.value,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? value / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 14)),
              Text(
                '$value orders (${(percentage * 100).toStringAsFixed(0)}%)',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}

class _ExportButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ExportButton({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.download, size: 20),
        onTap: onTap,
      ),
    );
  }
}

class _SimpleBarChart extends StatelessWidget {
  final List<double> data;

  const _SimpleBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Center(child: Text('No data'));

    final maxVal = data.reduce((a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: data.asMap().entries.map((entry) {
        final value = entry.value;
        final height = maxVal > 0 ? (value / maxVal) * 180 : 0.0;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${value.toInt()}',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
                const SizedBox(height: 4),
                Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.7),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
