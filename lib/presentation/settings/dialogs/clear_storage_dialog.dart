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
        // Mode 1: Before / On Date?
        // User request: "1.指定日期" (Assuming "Delete items OF this date" or "Before this date").
        // Context: Cleanup -> usually "Older than". But "1. Specific Date" could mean "Delete specific day".
        // Let's implement "Delete cached items older than or equal to this date" effectively.
        // Actually, if I select "2023-01-01", I probably want to clear space from "2023-01-01" backwards.
        // Or specific day implies "Delete just 2023-01-01"?
        // I will use "Older than (inclusive)" for cleanup utility.
        if (_selectedDate == null) {
          message = "请选择日期";
        } else {
          // Clear items BEFORE the NEXT day of selected date (so includes selected date)
          // Actually clearOlderThan clears "timestamp < date".
          // So if I pick 2024-01-01 (00:00).
          // And cached item is 2024-01-01 12:00.
          // clearOlderThan(2024-01-01 00:00) will NOT delete Cache 12:00.
          // To delete 2024-01-01 items, I should use date + 1 day.
          final target = _selectedDate!.add(const Duration(days: 1));
          await repo.clearOlderThan(target);
          message = "已清�?${_selectedDate.toString().split(' ')[0]} 之前的数�?;
        }
      } else if (index == 1) {
        // Mode 2: Range
        if (_selectedRange == null) {
          message = "请选择日期范围";
        } else {
          // timestampBetween is inclusive logic usually?
          // I implemented: timestampBetween(start, end).
          // Isar timestampBetween is inclusive.
          // RangePicker returns start (00:00) and end (00:00).
          // To include end day completely, add 1 day (or 23:59:59).
          final end = _selectedRange!.end
              .add(const Duration(days: 1))
              .subtract(const Duration(milliseconds: 1));
          await repo.clearRange(_selectedRange!.start, end);
          message = "已清理指定范围的数据";
        }
      } else if (index == 2) {
        // Mode 3: Past N Days
        final days = int.tryParse(_daysController.text);
        if (days == null || days <= 0) {
          message = "请输入有效天�?;
        } else {
          final date = DateTime.now().subtract(Duration(days: days));
          await repo.clearOlderThan(date);
          message = "已清�?$days 天前的数�?;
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
        height: 250, // Fixed height for tabs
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
                Tab(text: "自定义天�?),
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
                            ? "点击选择日期 (将清理此日期及之�?"
                            : "已�? ${_selectedDate.toString().split(' ')[0]}"),
                      ),
                      if (_selectedDate != null)
                        const Text("将删除该日期及之前的所有缓�?,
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
                            labelText: "输入过去经过的天�?,
                            helperText: "例如: 7 (清理7天前的数�?"),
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
