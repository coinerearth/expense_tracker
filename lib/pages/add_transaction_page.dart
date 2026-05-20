import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../models/category_mapping.dart';
import '../models/expense_categories.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

class AddTransactionPage extends StatefulWidget {
  final TransactionType type;
  final Transaction? transaction;

  const AddTransactionPage({
    super.key,
    required this.type,
    this.transaction,
  });

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage>
    with SingleTickerProviderStateMixin {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  // 支出一级和二级分类
  ExpenseCategory? _selectedPrimaryCategory;
  String? _selectedSubCategory; // 现在存储的是 category ID（如 'food-groceries'），而不是名称
  
  // 收入分类（简单模式）
  late String _selectedIncomeCategory;
  
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  late final Color _themeColor;

  // 收入分类列表
  final List<Map<String, dynamic>> _incomeCategories = [
    {'name': '工资', 'icon': Icons.work_rounded, 'color': const Color(0xFF22C55E)},
    {'name': '奖金', 'icon': Icons.emoji_events_rounded, 'color': const Color(0xFFF59E0B)},
    {'name': '投资', 'icon': Icons.trending_up_rounded, 'color': const Color(0xFF8B5CF6)},
    {'name': '兼职', 'icon': Icons.timer_rounded, 'color': const Color(0xFF3B82F6)},
    {'name': '红包', 'icon': Icons.redeem_rounded, 'color': const Color(0xFFEF4444)},
    {'name': '退款', 'icon': Icons.assignment_return_rounded, 'color': const Color(0xFF06B6D4)},
    {'name': '利息', 'icon': Icons.savings_rounded, 'color': const Color(0xFFEC4899)},
    {'name': '其他', 'icon': Icons.more_horiz_rounded, 'color': const Color(0xFF6B7280)},
  ];

  @override
  void initState() {
    super.initState();
    
    if (widget.type == TransactionType.expense) {
      _themeColor = AppColors.expense;
      // 初始化支出分类
      _selectedPrimaryCategory = expenseCategories.first;
    } else {
      _themeColor = AppColors.success;
      _selectedIncomeCategory = '工资';
    }

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();

    // 如果是编辑模式，解析分类
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _noteController.text = widget.transaction!.note;
      _selectedDate = DateTime.parse(widget.transaction!.date);

      if (widget.type == TransactionType.expense) {
        // 使用 category_mapping 将旧名称或ID转换为 category ID
        final mapping = getCategoryMappingByName(widget.transaction!.category);
        if (mapping != null) {
          // 找到映射，根据 primaryName 设置一级分类
          _selectedPrimaryCategory = expenseCategories.firstWhere(
            (c) => c.name == mapping.primaryName,
            orElse: () => expenseCategories.first,
          );
          // 存储 category ID
          _selectedSubCategory = mapping.id;
        } else {
          // 找不到映射时，使用默认分类
          _selectedPrimaryCategory = expenseCategories.first;
          _selectedSubCategory = _selectedPrimaryCategory!.subCategories.first;
        }
      } else {
        _selectedIncomeCategory = widget.transaction!.category;
      }
    } else if (widget.type == TransactionType.expense) {
      // 新增模式：初始化二级分类为第一个子分类
      _selectedSubCategory = _selectedPrimaryCategory!.subCategories.first;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _finalCategory {
    if (widget.type == TransactionType.expense) {
      // 支出存储 category ID（如 'food-groceries'）
      return _selectedSubCategory!;
    } else {
      return _selectedIncomeCategory;
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _themeColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showSnackBar('请输入有效的金额');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 获取用于后端存储的分类名称（支出转换为 "一级-二级" 格式）
      final categoryForBackend = widget.type == TransactionType.expense
          ? getCategoryStorageName(_finalCategory)
          : _finalCategory;

      if (widget.transaction != null) {
        // 编辑模式
        if (widget.type == TransactionType.expense) {
          await apiService.updateExpenseTransaction(
            id: widget.transaction!.id,
            amount: amount,
            category: categoryForBackend,
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
            note: _noteController.text.trim(),
          );
        } else {
          await apiService.updateIncomeTransaction(
            id: widget.transaction!.id,
            amount: amount,
            category: categoryForBackend,
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
            note: _noteController.text.trim(),
          );
        }
        if (mounted) {
          _showSnackBar('修改成功');
          Navigator.of(context).pop(true);
        }
      } else {
        // 添加模式
        if (widget.type == TransactionType.expense) {
          await apiService.createExpenseTransaction(
            amount: amount,
            category: categoryForBackend,
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
            note: _noteController.text.trim(),
          );
        } else {
          await apiService.createIncomeTransaction(
            amount: amount,
            category: categoryForBackend,
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
            note: _noteController.text.trim(),
          );
        }
        if (mounted) {
          _showSnackBar('添加成功');
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      if (mounted) _showSnackBar('操作失败: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    final isEdit = widget.transaction != null;
    final title = widget.type == TransactionType.expense ? '支出' : '收入';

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
            child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 22.w),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEdit ? '编辑$title' : '记$title',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAmountCard(),
              SizedBox(height: 24.h),
              if (widget.type == TransactionType.expense)
                _buildExpenseCategorySection()
              else
                _buildIncomeCategorySection(),
              SizedBox(height: 24.h),
              _buildDateCard(),
              SizedBox(height: 24.h),
              _buildNoteCard(),
              SizedBox(height: 32.h),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_themeColor, _themeColor.withAlpha(230)],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: _themeColor.withAlpha(77),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.type == TransactionType.expense ? '支出金额' : '收入金额',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withAlpha(204),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(26),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white.withAlpha(102),
                width: 1.5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '¥',
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(
                      fontSize: 36.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: Colors.white.withAlpha(128),
                        fontSize: 36.sp,
                      ),
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 支出二级分类选择
  Widget _buildExpenseCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择分类',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 16.h),
        
        // 一级分类（横向滚动）
        Container(
          height: 90.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: expenseCategories.length,
            itemBuilder: (context, index) {
              final category = expenseCategories[index];
              final isSelected = category.name == _selectedPrimaryCategory?.name;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPrimaryCategory = category;
                    _selectedSubCategory = category.subCategories.first;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72.w,
                  margin: EdgeInsets.only(right: 12.w),
                  decoration: BoxDecoration(
                    color: isSelected ? _themeColor : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isSelected ? 30 : 10),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category.icon,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        size: 28.w,
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        category.name,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
        SizedBox(height: 16.h),
        
        // 二级分类（网格）
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_selectedPrimaryCategory?.name} - 选择具体项目',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: 10.w,
                runSpacing: 10.h,
                children: _selectedPrimaryCategory?.subCategories.map((sub) {
                  // 根据当前一级分类和二级分类名称获取 category ID
                  final storageName = '${_selectedPrimaryCategory!.name}-$sub';
                  final mapping = getCategoryMappingByName(storageName);
                  final subCategoryId = mapping?.id ?? storageName;
                  final isSelected = subCategoryId == _selectedSubCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSubCategory = subCategoryId),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: isSelected ? _themeColor.withAlpha(20) : AppColors.background,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSelected ? _themeColor : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        sub,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? _themeColor : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }).toList() ?? [],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 收入分类选择（简单模式）
  Widget _buildIncomeCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择分类',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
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
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 1,
            ),
            itemCount: _incomeCategories.length,
            itemBuilder: (context, index) {
              final category = _incomeCategories[index];
              final isSelected = category['name'] == _selectedIncomeCategory;
              return GestureDetector(
                onTap: () => setState(() => _selectedIncomeCategory = category['name']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected ? (category['color'] as Color).withAlpha(26) : AppColors.background,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected ? category['color'] : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category['icon'],
                        color: isSelected ? category['color'] : AppColors.textSecondary,
                        size: 24.w,
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        category['name'],
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? category['color'] : AppColors.textSecondary,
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

  Widget _buildDateCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: _themeColor.withAlpha(20),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.calendar_today_rounded, color: _themeColor, size: 22.w),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '日期',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  DateFormat('yyyy年MM月dd日').format(_selectedDate),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _selectDate,
            icon: Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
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
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: _themeColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Icons.edit_note_rounded, color: _themeColor, size: 22.w),
              ),
              SizedBox(width: 14.w),
              Text(
                '备注（可选）',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: '添加备注信息...',
              hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14.sp),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.all(14.w),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              side: const BorderSide(color: AppColors.divider),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            child: Text(
              '取消',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _themeColor,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    '保存',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
