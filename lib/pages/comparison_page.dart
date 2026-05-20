import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

/// 收支对比页面
class ComparisonPage extends StatefulWidget {
  const ComparisonPage({super.key});

  @override
  State<ComparisonPage> createState() => _ComparisonPageState();
}

class _ComparisonPageState extends State<ComparisonPage> with AutomaticKeepAliveClientMixin {
  bool _isLoading = true;
  String _period = 'month';

  // 原始数据
  List<Transaction> _allIncomes = [];
  List<Transaction> _allExpenses = [];

  // 统计数据
  double _totalIncome = 0;
  double _totalExpense = 0;
  double _balance = 0;
  int _incomeCount = 0;
  int _expenseCount = 0;

  // 分类统计
  Map<String, double> _incomeByCategory = {};
  Map<String, double> _expenseByCategory = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // 获取所有数据（后端未正确处理 period 参数）
      final results = await Future.wait([
        apiService.getIncomesAsTransactions(),
        apiService.getExpensesAsTransactions(),
      ]);

      _allIncomes = results[0];
      _allExpenses = results[1];

      // 本地按周期过滤
      _applyPeriodFilter();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applyPeriodFilter() {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate;

    switch (_period) {
      case 'week':
        final weekday = now.weekday;
        startDate = DateTime(now.year, now.month, now.day - weekday + 1);
        endDate = DateTime(now.year, now.month, now.day + (7 - weekday), 23, 59, 59);
        break;
      case 'month':
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      case 'year':
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31, 23, 59, 59);
        break;
      default:
        startDate = DateTime(2000);
        endDate = DateTime(2100);
    }

    // 过滤收入
    final filteredIncomes = _allIncomes.where((e) {
      final date = DateTime.parse(e.date);
      return date.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
             date.isBefore(endDate.add(const Duration(seconds: 1)));
    }).toList();

    // 过滤支出
    final filteredExpenses = _allExpenses.where((e) {
      final date = DateTime.parse(e.date);
      return date.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
             date.isBefore(endDate.add(const Duration(seconds: 1)));
    }).toList();

    setState(() {
      _incomeCount = filteredIncomes.length;
      _expenseCount = filteredExpenses.length;
      _totalIncome = filteredIncomes.fold(0, (sum, t) => sum + t.amount);
      _totalExpense = filteredExpenses.fold(0, (sum, t) => sum + t.amount);
      _balance = _totalIncome - _totalExpense;

      // 分类统计
      _incomeByCategory = {};
      for (var t in filteredIncomes) {
        _incomeByCategory[t.category] = (_incomeByCategory[t.category] ?? 0) + t.amount;
      }

      _expenseByCategory = {};
      for (var t in filteredExpenses) {
        _expenseByCategory[t.category] = (_expenseByCategory[t.category] ?? 0) + t.amount;
      }

      _isLoading = false;
    });
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'zh_CN', symbol: '¥', decimalDigits: 2).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            _buildAppBar(),
            _buildPeriodSelector(),
            _buildSummaryCards(),
            _buildComparisonChart(),
            _buildCategoryComparison(),
            SliverPadding(padding: EdgeInsets.only(bottom: 20.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100.h,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.compare_arrows, color: Colors.white, size: 24.w),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        '收支对比',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildPeriodButton('week', '本周'),
              _buildPeriodButton('month', '本月'),
              _buildPeriodButton('year', '本年'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodButton(String period, String label) {
    final isSelected = _period == period;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!isSelected) {
            setState(() => _period = period);
            _applyPeriodFilter();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: '总收入',
                    amount: _totalIncome,
                    count: _incomeCount,
                    color: AppColors.success,
                    icon: Icons.add_circle,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildSummaryCard(
                    title: '总支出',
                    amount: _totalExpense,
                    count: _expenseCount,
                    color: AppColors.expense,
                    icon: Icons.remove_circle,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            _buildBalanceCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20.w),
              SizedBox(width: 6.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            _isLoading ? '---' : _formatCurrency(amount),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '$count笔记录',
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textSecondary.withAlpha(150),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    final isPositive = _balance >= 0;
    final color = isPositive ? AppColors.success : AppColors.expense;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPositive
              ? [const Color(0xFF22C55E), const Color(0xFF16A34A)]
              : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(77),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '结余',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withAlpha(230),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  isPositive ? '盈余' : '赤字',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _isLoading ? '---' : _formatCurrency(_balance.abs()),
                style: TextStyle(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: Colors.white,
                  size: 18.w,
                ),
                SizedBox(width: 8.w),
                Text(
                  isPositive ? '收入大于支出，继续保持！' : '支出超过收入，注意控制消费',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonChart() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '收支对比图',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(6),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isLoading ? _buildLoadingChart() : _buildChartContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingChart() {
    return Container(
      height: 200.h,
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildChartContent() {
    final total = _totalIncome + _totalExpense;
    final double incomeRatio = total > 0 ? _totalIncome / total : 0.0;
    final double expenseRatio = total > 0 ? _totalExpense / total : 0.0;

    return Column(
      children: [
        // 柱状图
        Row(
          children: [
            Expanded(
              child: _buildBar(
                label: '收入',
                amount: _totalIncome,
                ratio: incomeRatio,
                color: AppColors.success,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: _buildBar(
                label: '支出',
                amount: _totalExpense,
                ratio: expenseRatio,
                color: AppColors.expense,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        // 比例条
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Row(
            children: [
              if (incomeRatio > 0)
                Expanded(
                  flex: (incomeRatio * 100).toInt() + 1,
                  child: Container(
                    height: 12.h,
                    color: AppColors.success,
                  ),
                ),
              if (expenseRatio > 0)
                Expanded(
                  flex: (expenseRatio * 100).toInt() + 1,
                  child: Container(
                    height: 12.h,
                    color: AppColors.expense,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        // 图例
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem('收入占比', AppColors.success, incomeRatio),
            SizedBox(width: 24.w),
            _buildLegendItem('支出占比', AppColors.expense, expenseRatio),
          ],
        ),
      ],
    );
  }

  Widget _buildBar({
    required String label,
    required double amount,
    required double ratio,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: 120.h,
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: ratio > 0.05 ? ratio : (amount > 0 ? 0.05 : 0),
            child: Container(
              width: 60.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withAlpha(200),
                    color,
                  ],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
              ),
            ),
          ),
        ),
        Container(
          height: 1,
          color: AppColors.divider,
        ),
        SizedBox(height: 8.h),
        Text(
          _formatCurrency(amount),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, double ratio) {
    return Row(
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          '$label ${(ratio * 100).toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryComparison() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '分类对比',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            _buildCategorySection(
              '收入分类',
              _incomeByCategory,
              AppColors.success,
              emptyHint: '暂无数据',
            ),
            SizedBox(height: 16.h),
            _buildCategorySection('支出分类', _expenseByCategory, AppColors.expense),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    Map<String, double> data,
    Color color, {
    String? emptyHint,
  }) {
    if (data.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            Center(
              child: Column(
                children: [
                  Text(
                    '暂无数据',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (emptyHint != null) ...[
                    SizedBox(height: 8.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        emptyHint,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    final sortedEntries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = data.values.fold(0.0, (a, b) => a + b);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ...sortedEntries.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final percentage = total > 0 ? (item.value / total * 100) : 0.0;

            return Padding(
              padding: EdgeInsets.only(bottom: index < sortedEntries.length - 1 ? 12.h : 0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getDisplayCategory(item.key),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${_formatCurrency(item.value)} (${percentage.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Stack(
                    children: [
                      Container(
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: percentage / 100,
                        child: Container(
                          height: 6.h,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 获取显示用的分类名称
  String _getDisplayCategory(String category) {
    // 如果是二级分类格式 "一级-二级"，显示二级
    if (category.contains('-')) {
      return category.split('-').last;
    }
    return category;
  }
}
