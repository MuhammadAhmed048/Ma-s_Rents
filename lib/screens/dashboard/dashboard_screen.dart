import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/rent_invoice_provider.dart';
import '../../providers/electricity_invoice_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/gradient_stat_card.dart';
import '../../widgets/financial_overview_card.dart';
import '../../services/pdf_report_service.dart';
import '../../services/excel_export_service.dart';
import '../../services/excel_import_service.dart';
import '../../widgets/landlord_avatar.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshDashboard();
    });
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
    // For exact alarms on Android 12+ (API 31+)
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  void _refreshDashboard() {
    final propertyProvider = context.read<PropertyProvider>();
    final tenantProvider = context.read<TenantProvider>();
    final rentProvider = context.read<RentInvoiceProvider>();
    final elecProvider = context.read<ElectricityInvoiceProvider>();
    propertyProvider.loadAll();
    tenantProvider.loadAll();
    rentProvider.loadAll();
    elecProvider.loadAll();
    context.read<DashboardProvider>().updateStats(
      properties: propertyProvider.properties,
      tenants: tenantProvider.tenants,
      rentInvoices: rentProvider.allInvoices,
      electricityInvoices: elecProvider.allInvoices,
    );
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;
    final dashboard = context.watch<DashboardProvider>();
    final today = DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _refreshDashboard(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // AppBar-like area
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Ma Rents",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00C853),
                      ),
                    ),
                    const LandlordAvatar(),
                  ],
                ),
                const SizedBox(height: 20),

                // Greeting
                Text(
                  'Hello, ${landlord?.fullName ?? 'Landlord'}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Here's what's happening today, $today",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),

                // Export & Import buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _handleExport,
                          icon: const Icon(Icons.upload_file, size: 20),
                          label: const Text(
                            'Export Data',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2962FF),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _handleImport,
                          icon: const Icon(Icons.download, size: 20),
                          label: const Text(
                            'Import Data',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stats section
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Properties',
                        value: '${dashboard.totalProperties}',
                        icon: Icons.home_work,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: StatCard(
                        label: 'Total Tenants',
                        value: '${dashboard.totalTenants}',
                        icon: Icons.groups,
                        iconColor: const Color(0xFF7B1FA2),
                        iconBackgroundColor: const Color(0xFF7B1FA2).withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Financial section - Rent
                GradientStatCard(
                  label: 'Monthly Expected Rent',
                  value: Formatters.formatCurrency(dashboard.monthlyExpectedRent),
                  icon: Icons.account_balance_wallet,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFF1565C0)],
                  ),
                ),
                const SizedBox(height: 12),
                _buildFinancialRow(
                  leftLabel: 'COLLECTED RENT',
                  leftValue: Formatters.formatCurrency(dashboard.collectedRent),
                  leftColor: const Color(0xFF00C853),
                  leftIcon: Icons.check_circle,
                  rightLabel: 'PENDING RENT',
                  rightValue: Formatters.formatCurrency(dashboard.pendingRent),
                  rightColor: const Color(0xFFE53935),
                  rightIcon: Icons.warning,
                ),
                const SizedBox(height: 16),

                // Financial section - Electricity
                GradientStatCard(
                  label: 'Total Electricity Charges',
                  value: Formatters.formatCurrency(dashboard.totalElectricityCharges),
                  icon: Icons.electric_bolt,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFF1565C0)],
                  ),
                ),
                const SizedBox(height: 12),
                _buildFinancialRow(
                  leftLabel: 'COLLECTED ELECTRIC',
                  leftValue: Formatters.formatCurrency(dashboard.collectedElectricity),
                  leftColor: const Color(0xFF00C853),
                  leftIcon: Icons.check_circle,
                  rightLabel: 'PENDING ELECTRIC',
                  rightValue: Formatters.formatCurrency(dashboard.pendingElectricity),
                  rightColor: const Color(0xFFE53935),
                  rightIcon: Icons.warning,
                ),
                const SizedBox(height: 24),

                // Financial Summary Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Financial Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2962FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Current Month',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2962FF),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Rent Overview Card
                FinancialOverviewCard(
                  title: 'Rent Overview',
                  titleIcon: Icons.receipt_long,
                  totalExpectedLabel: 'Total Expected',
                  totalExpectedAmount: Formatters.formatCurrency(
                    dashboard.collectedRent + dashboard.pendingRent,
                  ),
                  collectedLabel: 'Collected',
                  collectedAmount: Formatters.formatCurrency(dashboard.collectedRent),
                  pendingLabel: 'Pending',
                  pendingAmount: Formatters.formatCurrency(dashboard.pendingRent),
                  progress: (dashboard.collectedRent + dashboard.pendingRent) > 0
                      ? dashboard.collectedRent /
                          (dashboard.collectedRent + dashboard.pendingRent)
                      : 0,
                  progressColor: const Color(0xFF2962FF),
                ),
                const SizedBox(height: 14),

                // Electricity Overview Card
                FinancialOverviewCard(
                  title: 'Electricity Overview',
                  titleIcon: Icons.electric_bolt,
                  totalExpectedLabel: 'Total Expected',
                  totalExpectedAmount: Formatters.formatCurrency(
                    dashboard.collectedElectricity + dashboard.pendingElectricity,
                  ),
                  collectedLabel: 'Collected',
                  collectedAmount:
                      Formatters.formatCurrency(dashboard.collectedElectricity),
                  pendingLabel: 'Pending',
                  pendingAmount:
                      Formatters.formatCurrency(dashboard.pendingElectricity),
                  progress: (dashboard.collectedElectricity +
                              dashboard.pendingElectricity) >
                          0
                      ? dashboard.collectedElectricity /
                          (dashboard.collectedElectricity +
                              dashboard.pendingElectricity)
                      : 0,
                  progressColor: const Color(0xFF7B1FA2),
                ),
                const SizedBox(height: 16),

                // Combined Total Income
                GradientStatCard(
                  label: 'Combined Total Income',
                  value: Formatters.formatCurrency(dashboard.combinedTotalIncome),
                  icon: Icons.trending_up,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF00BFA5)],
                  ),
                ),
                const SizedBox(height: 12),

                // Net Profit
                GradientStatCard(
                  label: 'Net Profit',
                  value: Formatters.formatCurrency(dashboard.netProfit),
                  icon: Icons.savings,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A237E), Color(0xFF283593)],
                  ),
                ),
                const SizedBox(height: 24),

                // Earnings Distribution Bar Chart
                _buildSectionTitle('Earnings Distribution'),
                const SizedBox(height: 14),
                _buildBarChart(dashboard),
                const SizedBox(height: 24),

                // Payment Status Donut Chart
                _buildSectionTitle('Payment Status'),
                const SizedBox(height: 14),
                _buildPieChart(dashboard),
                const SizedBox(height: 24),

                // Recent Transactions
                _buildRecentTransactions(dashboard),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialRow({
    required String leftLabel,
    required String leftValue,
    required Color leftColor,
    required IconData leftIcon,
    required String rightLabel,
    required String rightValue,
    required Color rightColor,
    required IconData rightIcon,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildSmallStatCard(leftLabel, leftValue, leftIcon, leftColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSmallStatCard(rightLabel, rightValue, rightIcon, rightColor),
        ),
      ],
    );
  }

  Widget _buildSmallStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A237E),
      ),
    );
  }

  Widget _buildBarChart(DashboardProvider dashboard) {
    final now = DateTime.now();
    final months = List.generate(3, (i) {
      final d = DateTime(now.year, now.month - 2 + i);
      return DateFormat('MMM').format(d);
    });

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (dashboard.collectedRent + dashboard.collectedElectricity)
                  .clamp(1000, double.infinity) *
              1.3,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx >= 0 && idx < months.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        months[idx],
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(3, (i) {
            final rentVal = i == 2
                ? dashboard.collectedRent
                : dashboard.collectedRent * (0.6 + i * 0.2);
            final elecVal = i == 2
                ? dashboard.collectedElectricity
                : dashboard.collectedElectricity * (0.5 + i * 0.25);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: rentVal > 0 ? rentVal : 100,
                  color: const Color(0xFF2962FF),
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: elecVal > 0 ? elecVal : 50,
                  color: const Color(0xFF00C853),
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPieChart(DashboardProvider dashboard) {
    final paid = dashboard.collectedRent + dashboard.collectedElectricity;
    final pending = dashboard.pendingRent + dashboard.pendingElectricity;
    final total = paid + pending;
    final paidPct = total > 0 ? (paid / total * 100) : 0.0;
    final pendingPct = total > 0 ? (pending / total * 100) : 0.0;

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: paidPct > 0 ? paidPct : 50,
                    color: const Color(0xFF00C853),
                    title: '${paidPct.round()}%',
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 40,
                  ),
                  PieChartSectionData(
                    value: pendingPct > 0 ? pendingPct : 50,
                    color: const Color(0xFFE53935),
                    title: '${pendingPct.round()}%',
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    radius: 40,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLegendItem('Paid', const Color(0xFF00C853)),
              const SizedBox(height: 10),
              _buildLegendItem('Pending', const Color(0xFFE53935)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactions(DashboardProvider dashboard) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            Row(
              children: [
                Icon(Icons.filter_list, color: Colors.grey.shade500, size: 22),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _showDateRangePickerDialog,
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text(
                    'Download',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF2962FF),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A237E),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'TENANT NAME',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'TYPE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'AMOUNT',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Table rows
              if (dashboard.recentTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No transactions yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ...dashboard.recentTransactions.take(10).map((t) {
                  final isRent = t['type'] == 'rent';
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade100),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            t['tenantName'] ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (isRent
                                      ? const Color(0xFF2962FF)
                                      : const Color(0xFF00C853))
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isRent ? 'Rent' : 'Electric',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isRent
                                    ? const Color(0xFF2962FF)
                                    : const Color(0xFF00C853),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            Formatters.formatCurrency(
                              (t['amount'] as num).toDouble(),
                            ),
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showDateRangePickerDialog() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Date Range',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildDateOption('Today', () {
              Navigator.pop(ctx);
              final now = DateTime.now();
              _generateReport(now, now);
            }),
            _buildDateOption('This Week', () {
              Navigator.pop(ctx);
              final now = DateTime.now();
              final start = now.subtract(Duration(days: now.weekday - 1));
              _generateReport(start, now);
            }),
            _buildDateOption('This Month', () {
              Navigator.pop(ctx);
              final now = DateTime.now();
              final start = DateTime(now.year, now.month, 1);
              _generateReport(start, now);
            }),
            _buildDateOption('Custom Range', () async {
              Navigator.pop(ctx);
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF2962FF),
                        onPrimary: Colors.white,
                        onSurface: Color(0xFF1A237E),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                _generateReport(picked.start, picked.end);
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDateOption(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, color: Color(0xFF1A237E), fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _generateReport(DateTime start, DateTime end) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final rentInvoices = context.read<RentInvoiceProvider>().allInvoices;
      final elecInvoices = context.read<ElectricityInvoiceProvider>().allInvoices;

      final file = await PdfReportService.generateTransactionsReport(
        startDate: start,
        endDate: end,
        rentInvoices: rentInvoices,
        electricityInvoices: elecInvoices,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        _showSuccessDialog(file);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: const Color(0xFFE53935),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showSuccessDialog(File file) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF00C853)),
            SizedBox(width: 8),
            Text('Success', style: TextStyle(color: Color(0xFF1A237E))),
          ],
        ),
        content: const Text('Report generated successfully. What would you like to do?'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Share.shareXFiles([XFile(file.path)], text: 'Transactions Report');
            },
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Share'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              OpenFilex.open(file.path);
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Open'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2962FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleExport() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      
      final exportService = ExcelExportService();
      final filePath = await exportService.exportToExcel();
      
      if (!mounted) return;
      Navigator.pop(context); // Close progress dialog
      
      // Show success with share option
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Export Successful'),
          content: const Text('Your data has been exported to Excel. Would you like to share it?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                exportService.shareExcel(filePath);
              },
              child: const Text('Share'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _handleImport() async {
    try {
      final importService = ExcelImportService();
      final filePath = await importService.pickExcelFile();
      if (filePath == null) return;
      
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Importing data...'),
            ],
          ),
        ),
      );
      
      final result = await importService.importFromExcel(filePath);
      
      if (!mounted) return;
      Navigator.pop(context); // Close progress dialog
      
      // Refresh all providers
      _refreshDashboard();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All data has been imported successfully.'),
          backgroundColor: Color(0xFF00C853),
        ),
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }
}
