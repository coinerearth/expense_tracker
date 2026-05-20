import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../main.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

/// 趋势图表页面 - 显示支出/收入的折线图
class TrendChartPage extends StatefulWidget {
  final TransactionType type;

  const TrendChartPage({
    super.key,
    required this.type,
  });

  @override
  State<TrendChartPage> createState() => _TrendChartPageState();
}

class _TrendChartPageState extends State<TrendChartPage> {
  bool _isLoading = true;
  String _period = 'month'; // week, month, year
  
  // 原始数据
  List<Transaction> _allTransactions = [];
  
  // 图表数据
  List<FlSpot> _dataPoints = [];
  List<String> _xLabels = [];
  double _maxY = 0;
  double _minY = 0;
  
  // 统计数据
  double _total = 0;
  double _average = 0;
  double _maxValue = 0;
  int _recordCount = 0;

  // 颜色配置
  late final Color _primaryColor;
  late final String _title;
  late final String _unit;

  @override
  void initState() {
    super.initState();
    _primaryColor = widget.type == TransactionType.expense 
        ? AppColors.expense 
        : AppColors.success;
    _title = widget.type == TransactionType.expense ? '支出趋势' : '收入趋势';
    _unit = widget.type == TransactionType.expense ? '支出' : '收入';
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // 获取所有数据（后端未正确处理 period 参数）
      if (widget.type == TransactionType.expense) {
        _allTransactions = await apiService.getExpensesAsTransactions();
      } else {
        _allTransactions = await apiService.getIncomesAsTransactions();
      }
      
      // 本地按周期过滤并处理
      _applyPeriodFilter();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applyPeriodFilter() {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate;
    int daysToShow;

    switch (_period) {
      case 'week':
        final weekday = now.weekday;
        startDate = DateTime(now.year, now.month, now.day - weekday + 1);
        endDate = DateTime(now.year, now.month, now.day + (7 - weekday), 23, 59, 59);
        daysToShow = 7;
        break;
      case 'month':
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        daysToShow = 30;
        break;
      case 'year':
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31, 23, 59, 59);
        daysToShow = 12;
        break;
      default:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        daysToShow = 30;
    }

    // 过滤数据
    final filteredTransactions = _allTransactions.where((e) {
      final date = DateTime.parse(e.date);
      return date.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
             date.isBefore(endDate.add(const Duration(seconds: 1)));
    }).toList();

    _processChartData(filteredTransactions, daysToShow, startDate, endDate);
    
    setState(() => _isLoading = false);
  }

  void _processChartData(List<Transaction> transactions, int daysToShow, DateTime startDate, DateTime endDate) {
    _recordCount = transactions.length;
    _total = transactions.fold(0, (sum, t) => sum + t.amount);
    _average = _recordCount > 0 ? _total / _recordCount : 0;
    _maxValue = transactions.isEmpty 
        ? 0 
        : transactions.map((t) => t.amount).reduce((a, b) => a > b ? a : b);

    // 按日期分组
    final Map<String, double> dailyData = {};
    
    if (_period == 'year') {
      // 按月份分组
      for (int i = 0; i < 12; i++) {
        final month = DateTime(startDate.year, i + 1, 1);
        final key = DateFormat('yyyy-MM').format(month);
        dailyData[key] = 0;
      }
      
      for (var t in transactions) {
        final date = DateTime.parse(t.date);
        final key = DateFormat('yyyy-MM').format(date);
        dailyData[key] = (dailyData[key] ?? 0) + t.amount;
      }
    } else {
      // 按天分组 - 根据实际日期范围
      final daysDiff = endDate.difference(startDate).inDays + 1;
      for (int i = 0; i < daysDiff; i++) {
        final date = startDate.add(Duration(days: i));
        final key = DateFormat('yyyy-MM-dd').format(date);
        dailyData[key] = 0;
      }
      
      for (var t in transactions) {
        final date = DateTime.parse(t.date);
        final key = DateFormat('yyyy-MM-dd').format(date);
        if (dailyData.containsKey(key)) {
          dailyData[key] = (dailyData[key] ?? 0) + t.amount;
        }
      }
    }

    // 生成图表数据点
    final sortedKeys = dailyData.keys.toList()..sort();
    _dataPoints = [];
    _xLabels = [];
    
    for (int i = 0; i < sortedKeys.length; i++) {
      final value = dailyData[sortedKeys[i]] ?? 0;
      _dataPoints.add(FlSpot(i.toDouble(), value));
      
      // 生成X轴标签
      if (_period == 'year') {
        // 显示月份
        final month = int.parse(sortedKeys[i].split('-')[1]);
        _xLabels.add('$month月');
      } else if (_period == 'week') {
        // 显示星期几
        final date = DateTime.parse(sortedKeys[i]);
        final weekdays = ['一', '二', '三', '四', '五', '六', '日'];
        _xLabels.add('周${weekdays[date.weekday - 1]}');
      } else {
        // 月份显示日期
        final day = int.parse(sortedKeys[i].split('-')[2]);
        if (i % 5 == 0 || i == sortedKeys.length - 1) {
          _xLabels.add('$day日');
        } else {
          _xLabels.add('');
        }
      }
    }

    // 计算Y轴范围
    final maxDataValue = dailyData.values.reduce((a, b) => a > b ? a : b);
    _maxY = maxDataValue > 0 ? maxDataValue * 1.2 : 100;
    _minY = 0;
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'zh_CN', symbol: '¥', decimalDigits: 2).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: _primaryColor,
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            _buildAppBar(),
            _buildPeriodSelector(),
            _buildStatsCards(),
            _buildChartCard(),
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
      backgroundColor: _primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.only(left: 56.w, bottom: 16.h),
        title: Row(
          children: [
            Text(
              _title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _primaryColor,
                _primaryColor.withAlpha(200),
              ],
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
            color: isSelected ? _primaryColor : Colors.transparent,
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

  Widget _buildStatsCards() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: _buildStatCard(
                '总$_unit',
                _isLoading ? '---' : _formatCurrency(_total),
                _primaryColor,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                '平均值',
                _isLoading ? '---' : _formatCurrency(_average),
                AppColors.primary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                '最高值',
                _isLoading ? '---' : _formatCurrency(_maxValue),
                AppColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_unit趋势图',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(16.w),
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
              child: _isLoading
                  ? _buildLoadingChart()
                  : _dataPoints.isEmpty
                      ? _buildEmptyChart()
                      : _buildLineChart(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingChart() {
    return Container(
      height: 250.h,
      alignment: Alignment.center,
      child: CircularProgressIndicator(
        color: _primaryColor,
      ),
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      height: 250.h,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48.w,
            color: AppColors.divider,
          ),
          SizedBox(height: 12.h),
          Text(
            '暂无数据',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart() {
    return Column(
      children: [
        SizedBox(
          height: 250.h,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: _maxY / 5,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: AppColors.divider,
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: _maxY / 5,
                    reservedSize: 50.w,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox.shrink();
                      return Text(
                        _formatShortCurrency(value),
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= _xLabels.length) {
                        return const SizedBox.shrink();
                      }
                      final label = _xLabels[index];
                      if (label.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (_dataPoints.length - 1).toDouble(),
              minY: _minY,
              maxY: _maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: _dataPoints,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: _primaryColor,
                  barWidth: 3.w,
                  isStrokeCapRound: true,
                  belowBarData: BarAreaData(
                    show: true,
                    color: _primaryColor.withAlpha(30),
                  ),
                  dotData: FlDotData(
                    show: _dataPoints.length <= 15,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4.w,
                        color: _primaryColor,
                        strokeWidth: 2.w,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  tooltipBgColor: Colors.black87,
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final index = spot.x.toInt();
                      final label = index >= 0 && index < _xLabels.length
                          ? _xLabels[index]
                          : '';
                      return LineTooltipItem(
                        '$label\n${_formatCurrency(spot.y)}',
                        TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatShortCurrency(double amount) {
    if (amount >= 10000) {
      return '${(amount / 10000).toStringAsFixed(1)}w';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k';
    }
    return amount.toStringAsFixed(0);
  }
}
