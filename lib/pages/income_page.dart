import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import 'add_transaction_page.dart';
import 'history_page.dart';
import 'trend_chart_page.dart';

class IncomePage extends StatefulWidget {
  const IncomePage({super.key});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> with AutomaticKeepAliveClientMixin {
  List<Transaction> _incomes = [];
  bool _isLoading = true;
  double _totalIncome = 0;
  String _period = 'month';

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
      final incomes = await apiService.getIncomesAsTransactions();
      
      // 本地日期过滤
      final filteredIncomes = _filterByPeriod(incomes);
      
      setState(() {
        _incomes = filteredIncomes;
        _totalIncome = filteredIncomes.fold(0, (sum, e) => sum + e.amount);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// 根据当前选中周期过滤收入记录
  List<Transaction> _filterByPeriod(List<Transaction> incomes) {
    final now = DateTime.now();
    
    switch (_period) {
      case 'week':
        final weekday = now.weekday;
        final startOfWeek = DateTime(now.year, now.month, now.day - weekday + 1);
        final endOfWeek = DateTime(now.year, now.month, now.day + (7 - weekday), 23, 59, 59);
        return incomes.where((e) {
          final date = DateTime.parse(e.date);
          return date.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
                 date.isBefore(endOfWeek.add(const Duration(seconds: 1)));
        }).toList();
        
      case 'month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return incomes.where((e) {
          final date = DateTime.parse(e.date);
          return date.isAfter(startOfMonth.subtract(const Duration(seconds: 1))) &&
                 date.isBefore(endOfMonth.add(const Duration(seconds: 1)));
        }).toList();
        
      case 'year':
        final startOfYear = DateTime(now.year, 1, 1);
        final endOfYear = DateTime(now.year, 12, 31, 23, 59, 59);
        return incomes.where((e) {
          final date = DateTime.parse(e.date);
          return date.isAfter(startOfYear.subtract(const Duration(seconds: 1))) &&
                 date.isBefore(endOfYear.add(const Duration(seconds: 1)));
        }).toList();
        
      default:
        return incomes;
    }
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'zh_CN', symbol: '¥', decimalDigits: 2).format(amount);
  }

  Future<void> _addIncome() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddTransactionPage(type: TransactionType.income),
      ),
    );
    if (result == true) _loadData();
  }

  Future<void> _editIncome(Transaction income) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTransactionPage(
          type: TransactionType.income,
          transaction: income,
        ),
      ),
    );
    if (result == true) _loadData();
  }

  Future<void> _deleteIncome(Transaction income) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: const Text('确认删除'),
        content: Text('确定要删除这条 ${_formatCurrency(income.amount)} 的收入记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('删除', style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await apiService.deleteTransaction(income.id, TransactionType.income);
        _loadData();
        if (mounted) _showSnackBar('删除成功');
      } catch (e) {
        if (mounted) _showSnackBar('删除失败: $e');
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16.w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.success,
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            _buildAppBar(),
            _buildPeriodSelector(),
            _buildStatsCard(),
            _buildIncomeList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'incomeFab',
        onPressed: _addIncome,
        backgroundColor: AppColors.success,
        icon: const Icon(Icons.add),
        label: const Text('记收入'),
      ),
    );
  }

  void _showTrendChart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const TrendChartPage(type: TransactionType.income),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100.h,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.success,
      actions: [
        Center(
          child: Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: GestureDetector(
              onTap: _showTrendChart,
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.show_chart, color: Colors.white, size: 20.w),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.only(left: 20.w, bottom: 16.h),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(51),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.add_circle, color: Colors.white, size: 20.w),
            ),
            SizedBox(width: 10.w),
            Text(
              '收入管理',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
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
            _loadData();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.success : Colors.transparent,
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

  Widget _buildStatsCard() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
            ),
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.success.withAlpha(77),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _period == 'week'
                    ? '本周收入'
                    : _period == 'month'
                        ? '本月收入'
                        : '本年收入',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withAlpha(230),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                _isLoading ? '---' : _formatCurrency(_totalIncome),
                style: TextStyle(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem('记录数', '${_incomes.length}笔'),
                  ),
                  Container(width: 1, height: 40.h, color: Colors.white.withAlpha(51)),
                  Expanded(
                    child: _buildStatItem(
                      '平均值',
                      _incomes.isEmpty ? '¥0.00' : _formatCurrency(_totalIncome / _incomes.length),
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

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.white.withAlpha(204),
          ),
        ),
      ],
    );
  }

  Widget _buildIncomeList() {
    // 只显示前5条，超过显示"查看更多"
    final displayIncomes = _incomes.take(5).toList();
    final hasMore = _incomes.length > 5;
    
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '收入明细',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const HistoryPage(type: TransactionType.income)))
                      .then((_) => _loadData()),
                  child: Text(
                    '查看更多',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.income,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _isLoading
                ? _buildLoadingList()
                : _incomes.isEmpty
                    ? _buildEmptyState()
                    : Column(
                        children: [
                          ...displayIncomes.asMap().entries.map((e) => _buildIncomeItem(e.value, e.key)).toList(),
                          if (hasMore)
                            GestureDetector(
                              onTap: () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const HistoryPage(type: TransactionType.income)))
                                  .then((_) => _loadData()),
                              child: Container(
                                margin: EdgeInsets.only(top: 12.h),
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(color: AppColors.divider),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '还有 ${_incomes.length - 5} 条记录',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14.w,
                                      color: AppColors.income,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingList() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14.h,
                      width: 80.w,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 12.h,
                      width: 120.w,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(40.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 56.w, color: AppColors.divider),
          SizedBox(height: 16.h),
          Text(
            '暂无收入记录',
            style: TextStyle(fontSize: 16.sp, color: AppColors.textSecondary),
          ),
          SizedBox(height: 8.h),
          Text(
            '点击右下角按钮添加',
            style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary.withAlpha(150)),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }

  Widget _buildIncomeItem(Transaction income, int index) {
    return Dismissible(
      key: Key(income.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: AppColors.expense.withAlpha(26),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(Icons.delete_rounded, color: AppColors.expense),
      ),
      confirmDismiss: (direction) async {
        _deleteIncome(income);
        return false;
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                _getCategoryIcon(income.category),
                color: AppColors.success,
                size: 22.w,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppColors.success.withAlpha(20),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          income.category,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '+${_formatCurrency(income.amount)}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          GestureDetector(
                            onTap: () => _editIncome(income),
                            child: Icon(
                              Icons.edit_outlined,
                              color: AppColors.textSecondary,
                              size: 18.w,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  if (income.note.isNotEmpty)
                    Text(
                      income.note,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    income.date,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textSecondary.withAlpha(150),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    const icons = {
      '工资': Icons.work_rounded,
      '奖金': Icons.emoji_events_rounded,
      '投资': Icons.trending_up_rounded,
      '兼职': Icons.timer_rounded,
      '红包': Icons.redeem_rounded,
      '退款': Icons.assignment_return_rounded,
      '利息': Icons.savings_rounded,
      '其他': Icons.more_horiz_rounded,
    };
    return icons[category] ?? Icons.add_circle_outline;
  }
}
