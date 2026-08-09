import 'package:flutter/material.dart';

class YearlyCalendarScreen extends StatefulWidget {
  const YearlyCalendarScreen({Key? key}) : super(key: key);

  @override
  _YearlyCalendarScreenState createState() => _YearlyCalendarScreenState();
}

class _YearlyCalendarScreenState extends State<YearlyCalendarScreen> {
  // Mock Data hỗ trợ cả sự kiện 1 ngày và sự kiện Nhiều Ngày (Date Range)
  final List<Map<String, String>> _specialEvents = [
    {
      'title': 'Kỳ thi Giữa Kỳ 📝',
      'dateRange': '15/08/2026 - 20/08/2026 (6 ngày)',
      'type': 'Học tập',
      'reminder': 'Nhắc trước 3 ngày 🔔',
      'daysCount': '6 ngày',
    },
    {
      'title': 'Du lịch cùng Gia đình 🏖️',
      'dateRange': '01/09/2026 - 05/09/2026 (5 ngày)',
      'type': 'Gia đình',
      'reminder': 'Nhắc trước 5 ngày 🔔',
      'daysCount': '5 ngày',
    },
    {
      'title': 'Sinh nhật Mẹ 🎂',
      'dateRange': '15/10/2026 (1 ngày)',
      'type': 'Gia đình',
      'reminder': 'Nhắc trước 1 ngày 🔔',
      'daysCount': '1 ngày',
    },
    {
      'title': 'Tuần lễ Đồ án Tốt nghiệp 🎓',
      'dateRange': '20/12/2026 - 27/12/2026 (8 ngày)',
      'type': 'Học tập',
      'reminder': 'Nhắc trước 7 ngày 🔔',
      'daysCount': '8 ngày',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch Sự kiện & Kỳ nghỉ 🗓️'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mock Calendar UI (Hiển thị tượng trưng dạng Grid với khoảng ngày được tô sáng)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.chevron_left, color: Colors.white54),
                      Text(
                        'Tháng 8 / 2026',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Header thứ trong tuần
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((day) {
                      return Text(day, style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold));
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  // Lưới ngày (Ngày 15 đến 20 được nối liền đại diện cho Sự kiện nhiều ngày)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: 31,
                    itemBuilder: (context, index) {
                      int day = index + 1;
                      // Ngày 15 -> 20 là kỳ thi giữa kỳ (Nhiều ngày)
                      bool isInRange = day >= 15 && day <= 20;
                      bool isStart = day == 15;
                      bool isEnd = day == 20;

                      return Container(
                        decoration: BoxDecoration(
                          color: isInRange ? Colors.pinkAccent.withOpacity(0.8) : Colors.transparent,
                          borderRadius: BorderRadius.horizontal(
                            left: isStart ? const Radius.circular(50) : Radius.zero,
                            right: isEnd ? const Radius.circular(50) : Radius.zero,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontWeight: isInRange ? FontWeight.bold : FontWeight.normal,
                            color: isInRange ? Colors.white : Colors.white70,
                          ),
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Danh sách Sự kiện & Kỳ nghỉ',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddMultiDayEventDialog,
                  icon: const Icon(Icons.date_range, size: 16),
                  label: const Text('Thêm sự kiện'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.black,
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),

            // Danh sách sự kiện (Có nhãn chuỗi ngày)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _specialEvents.length,
              itemBuilder: (context, index) {
                final event = _specialEvents[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.stars, color: Colors.pinkAccent),
                    ),
                    title: Text(event['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 12, color: Colors.white54),
                            const SizedBox(width: 4),
                            Text(event['dateRange']!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(event['reminder']!, style: const TextStyle(color: Colors.amberAccent, fontSize: 11)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.white38),
                      onPressed: () {
                        setState(() {
                          _specialEvents.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMultiDayEventDialog() {
    final titleController = TextEditingController();
    final startDateController = TextEditingController(text: '15/08/2026');
    final endDateController = TextEditingController(text: '20/08/2026');
    final reminderDaysController = TextEditingController(text: '3');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm Sự kiện / Chuỗi ngày'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Tên sự kiện', hintText: 'VD: Kỳ thi giữa kỳ, Du lịch...'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startDateController,
                        decoration: const InputDecoration(labelText: 'Từ ngày', hintText: '15/08/2026'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: endDateController,
                        decoration: const InputDecoration(labelText: 'Đến ngày', hintText: '20/08/2026'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reminderDaysController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Nhắc trước bao nhiêu ngày?', hintText: '3'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    String rangeStr = startDateController.text == endDateController.text
                        ? '${startDateController.text} (1 ngày)'
                        : '${startDateController.text} - ${endDateController.text}';
                    
                    _specialEvents.add({
                      'title': titleController.text,
                      'dateRange': rangeStr,
                      'type': 'Cá nhân',
                      'reminder': 'Nhắc trước ${reminderDaysController.text} ngày 🔔',
                      'daysCount': 'Nhiều ngày',
                    });
                  });
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm sự kiện chuỗi ngày mới!')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.black),
              child: const Text('Lưu sự kiện'),
            ),
          ],
        );
      },
    );
  }
}
