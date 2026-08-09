import 'package:flutter/material.dart';

class WeeklyPlannerScreen extends StatefulWidget {
  const WeeklyPlannerScreen({Key? key}) : super(key: key);

  @override
  _WeeklyPlannerScreenState createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  final List<String> _daysOfWeek = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'CN'];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lên lịch tuần mới 📅'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _daysOfWeek.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              title: Text(
                _daysOfWeek[index],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              subtitle: const Text('Chưa có lịch trình'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildInputRow('Học trên trường', 'VD: 07:00 - 11:30', Icons.school),
                      const SizedBox(height: 12),
                      _buildInputRow('Làm thêm', 'VD: 13:00 - 17:00', Icons.work),
                      const SizedBox(height: 12),
                      _buildInputRow('Thể thao / Tập luyện', 'VD: 17:30 - 18:30 (Gym, Chạy bộ...)', Icons.fitness_center),
                      const SizedBox(height: 12),
                      _buildInputRow('Khác / Giải trí', 'VD: 20:00 - 22:00', Icons.more_horiz),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Thêm mục'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.save),
                            label: const Text('Lưu ngày này'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                              foregroundColor: Theme.of(context).primaryColor,
                              elevation: 0,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã lưu lịch trình tuần!')),
              );
            },
            child: const Text('Xác nhận Lịch Tuần', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildInputRow(String label, String hint, IconData icon) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.white54, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        isDense: true,
      ),
    );
  }
}
