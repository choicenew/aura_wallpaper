import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/local/isar_service.dart';

class ClearStorageDialog extends ConsumerStatefulWidget {
  const ClearStorageDialog({super.key});

  @override
  ConsumerState<ClearStorageDialog> createState() => _ClearStorageDialogState();
}

class _ClearStorageDialogState extends ConsumerState<ClearStorageDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime? _selectedDate;
  DateTimeRange? _selectedRange;
  final TextEditingController _daysController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  Future<void> _performCleanup() async {
    final repo = ref.read(feedCacheRepositoryProvider);
    final index = _tabController.index;
    String message = "";

    try {
      if (index == 0) {
        if (_selectedDate == null) {
          message = "请选择日期";
        } else {
          final target = _selectedDate!.add(const Duration(days: 1));
          await repo.clearOlderThan(target);
          message = "已清理 ${_selectedDate.toString().split(' ')[0]} 之前的数据";
        }
      } else if (index == 1) {
        if (_selectedRange == null) {
          message = "请选择日期范围";
        } else {
          final end = _selectedRange!.end
              .add(const Duration(days: 1))
              .subtract(const Duration(milliseconds: 1));
          await repo.clearRange(_selectedRange!.start, end);
          message = "已清理指定范围的数据";
        }
      } else if (index == 2) {
        final days = int.tryParse(_daysController.text);
        if (days == null || days <= 0) {
          message = "请输入有效天数";
        } else {
          final date = DateTime.now().subtract(Duration(days: days));
          await repo.clearOlderThan(date);
          message = "已清理 $days 天前的数据";
        }
      }
    } catch (e) {
      message = "清理失败: $e";
    }

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("高级清理"),
      content: SizedBox(
        width: 300,
        height: 250,
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor:
                  Theme.of(context).colorScheme.onSurfaceVariant,
              tabs: const [
                Tab(text: "指定日期"),
                Tab(text: "日期范围"),
                Tab(text: "自定义天数"),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Specific Date
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                        child: Text(_selectedDate == null
                            ? "点击选择日期 (将清理此日期及之前)"
                            : "已选: ${_selectedDate.toString().split(' ')[0]}"),
                      ),
                      if (_selectedDate != null)
                        const Text("将删除该日期及之前的所有缓存",
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  // Tab 2: Range
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => _selectedRange = picked);
                          }
                        },
                        child: Text(_selectedRange == null
                            ? "点击选择范围"
                            : "${_selectedRange!.start.toString().split(' ')[0]} - ${_selectedRange!.end.toString().split(' ')[0]}"),
                      ),
                    ],
                  ),
                  // Tab 3: Past N Days
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextField(
                        controller: _daysController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: "输入过去经过的天数",
                            helperText: "例如: 7 (清理7天前的数据)"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("取消"),
        ),
        ElevatedButton(
          onPressed: _performCleanup,
          child: const Text("执行清理"),
        ),
      ],
    );
  }
}
