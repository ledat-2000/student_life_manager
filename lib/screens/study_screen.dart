import 'package:flutter/material.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({Key? key}) : super(key: key);

  @override
  _StudyScreenState createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  // Dữ liệu thời khóa biểu ban đầu rỗng 100% cho người dùng tự nhập
  final List<Map<String, String>> _timetable = [];

  // Bảng lịch học tuần (Grid): Map key theo dạng "Ca_Thứ", VD: "Sáng_T2"
  final Map<String, String> _timetableGrid = {
    'Sáng_T2': '', 'Sáng_T3': '', 'Sáng_T4': '', 'Sáng_T5': '', 'Sáng_T6': '', 'Sáng_T7': '',
    'Chiều_T2': '', 'Chiều_T3': '', 'Chiều_T4': '', 'Chiều_T5': '', 'Chiều_T6': '', 'Chiều_T7': '',
    'Tối_T2': '', 'Tối_T3': '', 'Tối_T4': '', 'Tối_T5': '', 'Tối_T6': '', 'Tối_T7': '',
  };

  // Danh sách Khung giờ & Ghi chú quan trọng trong ngày (Khởi tạo rỗng)
  final List<Map<String, dynamic>> _importantTimeSlotsToday = [];

  // Pomodoro state
  int _pomodoroSeconds = 25 * 60;
  bool _isPomodoroRunning = false;
  double _totalFocusHoursThisWeek = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Học tập & Lịch trình 📚'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 0. Bảng Thời khóa biểu tuần (Grid/Table chỉnh sửa trực tiếp)
            _buildWeeklyTimetableTable(context),
            const SizedBox(height: 24),

            // 1. KHUNG GIỜ & GHI CHÚ QUAN TRỌNG HÔM NAY
            _buildImportantTimeSlotsTodaySection(context),
            const SizedBox(height: 24),

            // 2. Đồng hồ Pomodoro & Thống kê tập trung
            _buildPomodoroCard(context),
            const SizedBox(height: 24),

            // 3. Thống kê thời gian tập trung (Bar chart)
            _buildFocusHistoryStats(context),
            const SizedBox(height: 24),

            // 4. Form thêm/sửa chi tiết lịch học
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thời khóa biểu chi tiết',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.add_box, color: Colors.greenAccent),
                  onPressed: _showAddClassDialog,
                )
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Nhấn dấu + để tự điền lịch học các môn trên trường.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 16),
            
            // Danh sách các môn học (Table / List)
            if (_timetable.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 36, color: Colors.white38),
                    const SizedBox(height: 8),
                    const Text('Chưa có danh sách môn học', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('Bấm dấu + ở trên để nhập môn học đầu tiên.', style: TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _timetable.length,
                itemBuilder: (context, index) {
                  final item = _timetable[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['day']!,
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(item['subject']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${item['time']} • ${item['room']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: 'Xóa môn học',
                        onPressed: () {
                          setState(() {
                            _timetable.removeAt(index);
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

  // --- 0. BẢNG THỜI KHÓA BIỂU TUẦN EDITABLE ---
  Widget _buildWeeklyTimetableTable(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bảng lịch học tuần',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
            ),
            ElevatedButton.icon(
              onPressed: _showEditTimetableGridDialog,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Chỉnh sửa bảng'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Table(
            border: TableBorder.symmetric(
              inside: const BorderSide(color: Colors.white12, width: 1),
            ),
            columnWidths: const {
              0: FixedColumnWidth(60),
            },
            children: [
              _buildTableRow(['Ca', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'], isHeader: true),
              _buildTableRow(['Sáng',
                _timetableGrid['Sáng_T2'] ?? '',
                _timetableGrid['Sáng_T3'] ?? '',
                _timetableGrid['Sáng_T4'] ?? '',
                _timetableGrid['Sáng_T5'] ?? '',
                _timetableGrid['Sáng_T6'] ?? '',
                _timetableGrid['Sáng_T7'] ?? '',
              ], session: 'Sáng'),
              _buildTableRow(['Chiều',
                _timetableGrid['Chiều_T2'] ?? '',
                _timetableGrid['Chiều_T3'] ?? '',
                _timetableGrid['Chiều_T4'] ?? '',
                _timetableGrid['Chiều_T5'] ?? '',
                _timetableGrid['Chiều_T6'] ?? '',
                _timetableGrid['Chiều_T7'] ?? '',
              ], session: 'Chiều'),
              _buildTableRow(['Tối',
                _timetableGrid['Tối_T2'] ?? '',
                _timetableGrid['Tối_T3'] ?? '',
                _timetableGrid['Tối_T4'] ?? '',
                _timetableGrid['Tối_T5'] ?? '',
                _timetableGrid['Tối_T6'] ?? '',
                _timetableGrid['Tối_T7'] ?? '',
              ], session: 'Tối'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '💡 Chạm vào ô bất kỳ hoặc bấm [Chỉnh sửa bảng] để điền môn học của bạn.',
          style: TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ],
    );
  }

  TableRow _buildTableRow(List<String> cells, {bool isHeader = false, String? session}) {
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7'];

    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? Colors.white.withOpacity(0.05) : null,
      ),
      children: cells.asMap().entries.map((entry) {
        int idx = entry.key;
        String cellText = entry.value;

        return GestureDetector(
          onTap: () {
            if (!isHeader && idx > 0 && session != null) {
              String dayKey = days[idx - 1];
              _showSingleCellEditDialog(session, dayKey);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
            child: Text(
              cellText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: (isHeader || cellText.isNotEmpty) ? FontWeight.bold : FontWeight.normal,
                color: isHeader
                    ? Colors.greenAccent
                    : (cellText.isEmpty ? Colors.white24 : Colors.white),
                fontSize: 12,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showSingleCellEditDialog(String session, String dayKey) {
    final gridKey = '${session}_$dayKey';
    final controller = TextEditingController(text: _timetableGrid[gridKey] ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Sửa ô: $session - $dayKey ✏️'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Môn học / Công việc',
              hintText: 'VD: Toán, Lập trình, Tiếng Trung, Đi làm...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _timetableGrid[gridKey] = '';
                });
                Navigator.pop(context);
              },
              child: const Text('Xóa ô này', style: TextStyle(color: Colors.redAccent)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _timetableGrid[gridKey] = controller.text.trim();
                });
                Navigator.pop(context);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  void _showEditTimetableGridDialog() {
    String selectedSession = 'Sáng';
    String selectedDay = 'T2';
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Chỉnh sửa Bảng Lịch Học Tuần 📅'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedSession,
                          decoration: const InputDecoration(labelText: 'Ca học'),
                          items: ['Sáng', 'Chiều', 'Tối'].map((s) {
                            return DropdownMenuItem(value: s, child: Text(s));
                          }).toList(),
                          onChanged: (v) => setDialogState(() => selectedSession = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedDay,
                          decoration: const InputDecoration(labelText: 'Thứ'),
                          items: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7'].map((d) {
                            return DropdownMenuItem(value: d, child: Text(d));
                          }).toList(),
                          onChanged: (v) => setDialogState(() => selectedDay = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: 'Tên môn học / Hoạt động',
                      hintText: 'VD: Lập trình, Tiếng Trung, Đi làm...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Đặt lại bảng rỗng?'),
                        content: const Text('Tất cả các môn trên bảng sẽ được xóa trắng hoàn toàn.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                            onPressed: () {
                              setState(() {
                                _timetableGrid.updateAll((key, value) => '');
                              });
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: const Text('Xóa sạch bảng'),
                          )
                        ],
                      ),
                    );
                  },
                  child: const Text('Xóa toàn bộ bảng', style: TextStyle(color: Colors.redAccent)),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      setState(() {
                        _timetableGrid['${selectedSession}_$selectedDay'] = controller.text.trim();
                      });
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Lưu vào bảng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- 1. KHUNG GIỜ & GHI CHÚ QUAN TRỌNG HÔM NAY ---
  Widget _buildImportantTimeSlotsTodaySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(Icons.notification_important, color: Colors.amberAccent, size: 22),
                SizedBox(width: 8),
                Text(
                  'Ghi chú & Khung giờ quan trọng',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.amberAccent),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _showAddImportantSlotDialog,
              icon: const Icon(Icons.add_alarm, size: 16),
              label: const Text('Note khung giờ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            )
          ],
        ),
        const SizedBox(height: 12),
        if (_importantTimeSlotsToday.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.amberAccent),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Chưa có ghi chú khung giờ nào. Bấm [Note khung giờ] để hẹn giờ nhắc học/thi/nộp bài!',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
              ],
            ),
          )
        else
          ..._importantTimeSlotsToday.asMap().entries.map((entry) {
            int idx = entry.key;
            var item = entry.value;
            bool isNotify = item['isNotifyEnabled'] as bool;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item['timeSlot'],
                      style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(item['note'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isNotify ? Icons.notifications_active : Icons.notifications_off,
                      color: isNotify ? Colors.greenAccent : Colors.white38,
                      size: 20,
                    ),
                    tooltip: isNotify ? 'Đã bật nhắc nhở' : 'Bật nhắc nhở',
                    onPressed: () {
                      setState(() {
                        item['isNotifyEnabled'] = !isNotify;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.white38),
                    onPressed: () {
                      setState(() {
                        _importantTimeSlotsToday.removeAt(idx);
                      });
                    },
                  )
                ],
              ),
            );
          }).toList(),
      ],
    );
  }

  void _showAddImportantSlotDialog() {
    final titleController = TextEditingController();
    final timeSlotController = TextEditingController(text: '10:00 - 11:30');
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Note Khung giờ Quan trọng Hôm nay ⚡'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tên việc / Môn quan trọng', hintText: 'VD: Kiểm tra giữa kỳ')),
              const SizedBox(height: 8),
              TextField(controller: timeSlotController, decoration: const InputDecoration(labelText: 'Khung giờ', hintText: '10:00 - 11:30')),
              const SizedBox(height: 8),
              TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Ghi chú thêm', hintText: 'VD: Nhớ nộp file PDF')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty) {
                  setState(() {
                    _importantTimeSlotsToday.add({
                      'timeSlot': timeSlotController.text.trim(),
                      'title': titleController.text.trim(),
                      'note': noteController.text.trim().isEmpty ? 'Không có ghi chú' : noteController.text.trim(),
                      'isNotifyEnabled': true,
                    });
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black),
              child: const Text('Lưu & Bật thông báo'),
            ),
          ],
        );
      },
    );
  }

  // --- 2. POMODORO CARD ---
  Widget _buildPomodoroCard(BuildContext context) {
    int minutes = _pomodoroSeconds ~/ 60;
    int seconds = _pomodoroSeconds % 60;
    String timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.timer, size: 48, color: Theme.of(context).primaryColor),
          const SizedBox(height: 8),
          Text(
            timeStr,
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 4),
          const Text('Focus Mode - Tập trung cao độ 🎯', style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isPomodoroRunning = !_isPomodoroRunning;
              });
            },
            icon: Icon(_isPomodoroRunning ? Icons.pause : Icons.play_arrow),
            label: Text(_isPomodoroRunning ? 'Tạm dừng' : 'Bắt đầu học'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. THỐNG KÊ TẬP TRUNG ---
  Widget _buildFocusHistoryStats(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Thống kê Tập trung (Tuần này) ⏱️', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Tổng: ${_totalFocusHoursThisWeek.toStringAsFixed(1)} giờ', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBarChartItem('T2', 0.0, '0h'),
              _buildBarChartItem('T3', 0.0, '0h'),
              _buildBarChartItem('T4', 0.0, '0h'),
              _buildBarChartItem('T5', 0.0, '0h'),
              _buildBarChartItem('T6', 0.0, '0h'),
              _buildBarChartItem('T7', 0.0, '0h'),
              _buildBarChartItem('CN', 0.0, '0h'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartItem(String day, double heightRatio, String label) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white54)),
        const SizedBox(height: 4),
        Container(
          height: 60 * heightRatio > 4 ? 60 * heightRatio : 4,
          width: 14,
          decoration: BoxDecoration(
            color: heightRatio > 0 ? Colors.greenAccent : Colors.white12,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(day, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  void _showAddClassDialog() {
    final dayController = TextEditingController(text: 'Thứ 2');
    final timeController = TextEditingController(text: '07:00 - 09:30');
    final subjectController = TextEditingController();
    final roomController = TextEditingController(text: 'Phòng 101');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm Môn Học Mới 📖'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Tên môn học', hintText: 'VD: Tiếng Trung, CSDL...')),
              const SizedBox(height: 8),
              TextField(controller: dayController, decoration: const InputDecoration(labelText: 'Thứ trong tuần', hintText: 'VD: Thứ 2, Thứ 4...')),
              const SizedBox(height: 8),
              TextField(controller: timeController, decoration: const InputDecoration(labelText: 'Thời gian', hintText: 'VD: 07:00 - 09:30')),
              const SizedBox(height: 8),
              TextField(controller: roomController, decoration: const InputDecoration(labelText: 'Phòng học', hintText: 'VD: Phòng A-302')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                if (subjectController.text.trim().isNotEmpty) {
                  setState(() {
                    _timetable.add({
                      'day': dayController.text.trim(),
                      'time': timeController.text.trim(),
                      'subject': subjectController.text.trim(),
                      'room': roomController.text.trim(),
                    });
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }
}
