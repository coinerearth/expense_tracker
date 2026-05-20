import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/expense.dart';
import '../models/transaction.dart';
import '../models/expense_categories.dart';
import '../services/api_service.dart';
import 'add_transaction_page.dart';

class HistoryPage extends StatefulWidget {
  final TransactionType type;
  
  const HistoryPage({
    super.key,
    this.type = TransactionType.expense,
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> with SingleTickerProviderStateMixin {
  List<Transaction> _allTransactions = [];
  List<Transaction> _filteredTransactions = [];
  List<Transaction> _displayedTransactions = [];
  
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _selectedCategory;
  
  // 分页相关
  static const int _pageSize = 20;
  int _currentPage = 0;
  bool _hasMoreData = true;
  
  // 日期筛选
  DateTime? _startDate;
  DateTime? _endDate;
  String _dateFilterText = '全部时间';
  
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  final ScrollController _scrollController = ScrollController();

  // 使用统一的分类配置
  List<Map<String, dynamic>> get _categories {
    final cats = expenseCategories.map((c) => {
      'name': c.name,
      'icon': c.icon,
    }).toList();
    // 添加"全部"选项到开头
    return [
      {'name': '全部', 'icon': Icons.apps_rounded},
      ...cats,
    ];
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 100) {
      _loadMoreData();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _currentPage = 0;
      _hasMoreData = true;
    });
    
    try {
      // 根据类型获取记录
      List<Transaction> transactions;
      if (widget.type == TransactionType.expense) {
        transactions = await apiService.getExpensesAsTransactions();
      } else {
        transactions = await apiService.getIncomesAsTransactions();
      }
      
      // 按日期排序（最新的在前）
      transactions.sort((a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)));
      
      _allTransactions = transactions;
      _applyFilters();
      
      _controller.forward();
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    var filtered = _allTransactions;
    
    // 应用分类筛选
    if (_selectedCategory != null && _selectedCategory != '全部') {
      filtered = filtered.where((t) => 
        t.category.contains(_selectedCategory!)
      ).toList();
    }
    
    // 应用日期筛选
    if (_startDate != null) {
      filtered = filtered.where((t) {
        final date = DateTime.parse(t.date);
        return date.isAfter(_startDate!.subtract(const Duration(days: 1))) ||
               date.isAtSameMomentAs(_startDate!);
      }).toList();
    }
    
    if (_endDate != null) {
      filtered = filtered.where((t) {
        final date = DateTime.parse(t.date);
        return date.isBefore(_endDate!.add(const Duration(days: 1))) ||
               date.isAtSameMomentAs(_endDate!);
      }).toList();
    }
    
    setState(() {
      _filteredTransactions = filtered;
      _currentPage = 0;
      _hasMoreData = true;
      _displayedTransactions = [];
    });
    
    _loadMoreData();
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore || !_hasMoreData) return;
    
    setState(() => _isLoadingMore = true);
    
    // 模拟网络延迟
    await Future.delayed(const Duration(milliseconds: 300));
    
    final startIndex = _currentPage * _pageSize;
    final endIndex = startIndex + _pageSize;
    
    if (startIndex >= _filteredTransactions.length) {
      setState(() {
        _hasMoreData = false;
        _isLoadingMore = false;
      });
      return;
    }
    
    final newItems = _filteredTransactions.sublist(
      startIndex,
      endIndex > _filteredTransactions.length ? _filteredTransactions.length : endIndex,
    );
    
    setState(() {
      _displayedTransactions.addAll(newItems);
      _currentPage++;
      _hasMoreData = endIndex < _filteredTransactions.length;
      _isLoadingMore = false;
    });
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: const Text('确认删除'),
        content: Text('确定要删除这条 ${transaction.type == TransactionType.expense ? '支出' : '收入'}记录吗？'),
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
        await apiService.deleteTransaction(transaction.id, transaction.type);
        _loadData();
        if (mounted) _showSnackBar('删除成功');
      } catch (e) {
        if (mounted) _showSnackBar('删除失败: $e');
      }
    }
  }

  Future<void> _editTransaction(Transaction transaction) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTransactionPage(
          type: transaction.type,
          transaction: transaction,
        ),
      ),
    );
    if (result == true) {
      _loadData();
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

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'zh_CN', symbol: '¥', decimalDigits: 2).format(amount);
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        if (_startDate == _endDate) {
          _dateFilterText = DateFormat('MM/dd').format(_startDate!);
        } else {
          _dateFilterText = '${DateFormat('MM/dd').format(_startDate!)}-${DateFormat('MM/dd').format(_endDate!)}';
        }
      });
      _applyFilters();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _dateFilterText = '全部时间';
    });
    _applyFilters();
  }

  Color get _themeColor => widget.type == TransactionType.expense ? AppColors.expense : AppColors.income;
  String get _title => widget.type == TransactionType.expense ? '支出记录' : '收入记录';
  String get _addLabel => widget.type == TransactionType.expense ? '记支出' : '记收入';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 22.w),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600)),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            child: TextButton.icon(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(
                    builder: (_) => AddTransactionPage(type: widget.type),
                  ))
                  .then((_) => _loadData()),
              icon: Icon(Icons.add_rounded, size: 20.w),
              label: Text(_addLabel),
              style: TextButton.styleFrom(foregroundColor: _themeColor),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildFilterSection(),
            Expanded(child: _buildTransactionList()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        // 日期筛选
        Container(
          height: 44.h,
          margin: EdgeInsets.only(bottom: 12.h),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            children: [
              _buildDateChip('全部时间', null, null),
              SizedBox(width: 10.w),
              _buildDateChip('今天', DateTime.now(), DateTime.now()),
              SizedBox(width: 10.w),
              _buildDateChip('本周', _getStartOfWeek(), DateTime.now()),
              SizedBox(width: 10.w),
              _buildDateChip('本月', _getStartOfMonth(), DateTime.now()),
              SizedBox(width: 10.w),
              _buildCustomDateChip(),
            ],
          ),
        ),
        // 分类筛选
        Container(
          height: 44.h,
          margin: EdgeInsets.only(bottom: 12.h),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = (_selectedCategory ?? '全部') == category['name'];
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedCategory = category['name']);
                  _applyFilters();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: 10.w),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected ? _themeColor : Colors.white,
                    borderRadius: BorderRadius.circular(22.r),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: _themeColor.withAlpha(77),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        category['icon'],
                        size: 16.w,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        category['name'],
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  DateTime _getStartOfWeek() {
    final now = DateTime.now();
    final weekday = now.weekday;
    return DateTime(now.year, now.month, now.day - weekday + 1);
  }

  DateTime _getStartOfMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  Widget _buildDateChip(String label, DateTime? start, DateTime? end) {
    final isSelected = _startDate == start && _endDate == end && start != null ||
                       (label == '全部时间' && _startDate == null && _endDate == null);
    
    return GestureDetector(
      onTap: () {
        if (label == '全部时间') {
          _clearDateFilter();
        } else {
          setState(() {
            _startDate = start;
            _endDate = end;
            _dateFilterText = label;
          });
          _applyFilters();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? _themeColor : Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _themeColor.withAlpha(77),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomDateChip() {
    final isCustom = _startDate != null && 
                     !(_startDate == _getStartOfWeek() && _endDate == DateTime.now()) &&
                     !(_startDate == _getStartOfMonth() && _endDate == DateTime.now()) &&
                     !(_startDate == DateTime.now() && _endDate == DateTime.now());
    
    return GestureDetector(
      onTap: _selectDateRange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isCustom ? _themeColor : Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: isCustom
              ? [
                  BoxShadow(
                    color: _themeColor.withAlpha(77),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 14.w,
              color: isCustom ? Colors.white : AppColors.textSecondary,
            ),
            SizedBox(width: 6.w),
            Text(
              isCustom ? _dateFilterText : '自定义',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: isCustom ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_displayedTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64.w, color: AppColors.divider),
            SizedBox(height: 16.h),
            Text(
              '暂无记录',
              style: TextStyle(fontSize: 16.sp, color: AppColors.textSecondary),
            ),
            if (_startDate != null || _selectedCategory != null)
              TextButton(
                onPressed: () {
                  _clearDateFilter();
                  setState(() => _selectedCategory = '全部');
                  _applyFilters();
                },
                child: const Text('清除筛选条件'),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadData,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: _displayedTransactions.length + (_hasMoreData ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _displayedTransactions.length) {
            return _buildLoadingIndicator();
          }
          
          final transaction = _displayedTransactions[index];
          return Dismissible(
            key: Key(transaction.id),
            direction: DismissDirection.endToStart,
            background: Container(
              margin: EdgeInsets.only(bottom: 10.h),
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20.w),
              decoration: BoxDecoration(
                color: _themeColor.withAlpha(26),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                Icons.delete_rounded,
                color: _themeColor,
              ),
            ),
            confirmDismiss: (direction) async {
              await _deleteTransaction(transaction);
              return false;
            },
            child: _buildTransactionItem(transaction),
          );
        },
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20.w,
            height: 20.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _themeColor,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            '加载中...',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    final isExpense = widget.type == TransactionType.expense;
    final color = isExpense ? AppColors.expense : AppColors.income;
    final prefix = isExpense ? '-' : '+';
    
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              isExpense ? Icons.remove_circle : Icons.add_circle,
              color: color,
              size: 24.w,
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
                        color: color.withAlpha(20),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        transaction.category,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '$prefix${_formatCurrency(transaction.amount)}',
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        GestureDetector(
                          onTap: () => _editTransaction(transaction),
                          child: Icon(
                            Icons.edit_outlined,
                            color: AppColors.textSecondary,
                            size: 20.w,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      transaction.date,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (transaction.note.isNotEmpty)
                      Expanded(
                        child: Text(
                          transaction.note,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
