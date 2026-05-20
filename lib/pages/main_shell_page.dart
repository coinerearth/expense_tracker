import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../main.dart';
import 'expense_page.dart';
import 'income_page.dart';
import 'me_page.dart';
import 'comparison_page.dart';

/// Tab 配置模型 - 支持扩展
class TabItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;

  const TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.page,
  });
}

/// 主页面外壳 - 底部 Tab 导航
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;
  
  // Tab 配置列表 - 可扩展
  late final List<TabItem> _tabs;
  
  @override
  void initState() {
    super.initState();
    _tabs = [
      const TabItem(
        label: '支出',
        icon: Icons.remove_circle_outline,
        activeIcon: Icons.remove_circle,
        page: ExpensePage(),
      ),
      const TabItem(
        label: '收入',
        icon: Icons.add_circle_outline,
        activeIcon: Icons.add_circle,
        page: IncomePage(),
      ),
      const TabItem(
        label: '对比',
        icon: Icons.compare_arrows_outlined,
        activeIcon: Icons.compare_arrows,
        page: ComparisonPage(),
      ),
      const TabItem(
        label: '我的',
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        page: MePage(),
      ),
    ];
  }

  void _onTabChanged(int index) {
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
    }
  }

  /// 切换到指定 Tab（供子页面调用）
  void switchToTab(int index) {
    if (index >= 0 && index < _tabs.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs.map((tab) => tab.page).toList(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _tabs.asMap().entries.map((entry) {
              final index = entry.key;
              final tab = entry.value;
              final isSelected = index == _currentIndex;
              
              return GestureDetector(
                onTap: () => _onTabChanged(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withAlpha(20) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: isSelected ? 1.1 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isSelected ? tab.activeIcon : tab.icon,
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          size: 24.w,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        tab.label,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
