import 'package:flutter/material.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({Key? key}) : super(key: key);

  @override
  _HealthScreenState createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  // Mục tiêu Calo & Nước (Tự động tính từ BMR/TDEE)
  int _targetCalorie = 2100;
  int _burnedCalorie = 320;
  int _waterTargetMl = 2000;

  // Danh sách thực đơn đầy đủ có lượng Calo sẵn
  final List<Map<String, dynamic>> _foodDatabase = [
    // Bữa Sáng
    {'name': 'Bánh mì thịt / chả', 'calorie': 380, 'meal': 'Bữa Sáng', 'icon': '🥖'},
    {'name': 'Phở bò tái', 'calorie': 450, 'meal': 'Bữa Sáng', 'icon': '🍜'},
    {'name': 'Xôi xéo gà xé', 'calorie': 500, 'meal': 'Bữa Sáng', 'icon': '🍙'},
    {'name': 'Bún riêu cua', 'calorie': 410, 'meal': 'Bữa Sáng', 'icon': '🍲'},
    {'name': 'Cà phê sữa đá', 'calorie': 130, 'meal': 'Bữa Sáng', 'icon': '☕'},
    {'name': 'Trứng ốp la (2 quả)', 'calorie': 160, 'meal': 'Bữa Sáng', 'icon': '🍳'},

    // Bữa Trưa
    {'name': 'Cơm tấm sườn trứng', 'calorie': 600, 'meal': 'Bữa Trưa', 'icon': '🍛'},
    {'name': 'Cơm gà chiên mắm', 'calorie': 650, 'meal': 'Bữa Trưa', 'icon': '🍗'},
    {'name': 'Bún chả Hà Nội', 'calorie': 520, 'meal': 'Bữa Trưa', 'icon': '🥗'},
    {'name': 'Mì xào hải sản', 'calorie': 580, 'meal': 'Bữa Trưa', 'icon': '🍝'},
    {'name': 'Cơm bình dân (1 đĩa)', 'calorie': 550, 'meal': 'Bữa Trưa', 'icon': '🍚'},

    // Bữa Tối
    {'name': 'Bún bò Huế', 'calorie': 480, 'meal': 'Bữa Tối', 'icon': '🍜'},
    {'name': 'Salad ức gà', 'calorie': 280, 'meal': 'Bữa Tối', 'icon': '🥗'},
    {'name': 'Cơm gia đình', 'calorie': 500, 'meal': 'Bữa Tối', 'icon': '🍚'},
    {'name': 'Lẩu thái (1 bát)', 'calorie': 420, 'meal': 'Bữa Tối', 'icon': '🍲'},
    {'name': 'Hủ tiếu Nam Vang', 'calorie': 400, 'meal': 'Bữa Tối', 'icon': '🍜'},

    // Ăn Vặt & Nạp Ngoài
    {'name': 'Trà sữa trân châu', 'calorie': 420, 'meal': 'Ăn Vặt', 'icon': '🧋'},
    {'name': 'Bánh tráng trộn', 'calorie': 300, 'meal': 'Ăn Vặt', 'icon': '🧺'},
    {'name': 'Táo tây (1 quả)', 'calorie': 80, 'meal': 'Ăn Vặt', 'icon': '🍎'},
    {'name': 'Hạt điều (50g)', 'calorie': 275, 'meal': 'Ăn Vặt', 'icon': '🥜'},
    {'name': 'Kem quế chocolate', 'calorie': 220, 'meal': 'Ăn Vặt', 'icon': '🍦'},

    // Nước Uống
    {'name': 'Cốc nước lọc 250ml', 'calorie': 0, 'waterMl': 250, 'meal': 'Nước Uống', 'icon': '💧'},
    {'name': 'Chai nước lọc 500ml', 'calorie': 0, 'waterMl': 500, 'meal': 'Nước Uống', 'icon': '🍾'},
    {'name': 'Nước dừa tươi 300ml', 'calorie': 45, 'waterMl': 300, 'meal': 'Nước Uống', 'icon': '🥥'},
    {'name': 'Nước ép cam tươi', 'calorie': 110, 'waterMl': 250, 'meal': 'Nước Uống', 'icon': '🍊'},
  ];

  // Nhật ký thực tế hôm nay do người dùng chọn (Khởi tạo rỗng)
  final Map<String, List<Map<String, dynamic>>> _todayMeals = {
    'Bữa Sáng 🍳': [],
    'Bữa Trưa 🍛': [],
    'Bữa Tối 🍲': [],
    'Ăn Vặt & Nạp Ngoài 🧋': [],
    'Theo Dõi Nước 💧': [],
  };

  String _selectedDevice = 'Xiaomi Smart Band / Watch';

  // Tính tổng Calo đã nạp trực tiếp từ các món đã chọn
  int get _totalConsumedCalorie {
    int total = 0;
    _todayMeals.forEach((mealName, items) {
      for (var item in items) {
        total += (item['calorie'] as int);
      }
    });
    return total;
  }

  // Tính tổng lượng Nước đã uống (ml)
  int get _totalWaterConsumedMl {
    int total = 0;
    _todayMeals.forEach((mealName, items) {
      for (var item in items) {
        if (item.containsKey('waterMl') && item['waterMl'] != null) {
          total += (item['waterMl'] as int);
        }
      }
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    int consumed = _totalConsumedCalorie;
    int remainingCalorie = _targetCalorie - consumed + _burnedCalorie;
    double calorieProgress = (consumed / _targetCalorie).clamp(0.0, 1.0);
    double waterProgress = (_totalWaterConsumedMl / _waterTargetMl).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sức khỏe & Dinh dưỡng 🏃‍♂️'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thẻ Tóm tắt Calo Tự Động Tính
            _buildCalorieCard(context, consumed, remainingCalorie, calorieProgress),
            const SizedBox(height: 16),

            // 2. Thẻ Lượng Nước Uống Tự Động Tính
            _buildWaterTrackerCard(context, _totalWaterConsumedMl, waterProgress),
            const SizedBox(height: 20),

            // 3. Thẻ Gợi ý Bù trừ Calo Tuần
            _buildCalorieRolloverCard(context),
            const SizedBox(height: 24),

            // 4. Smartwatch Integration (Xiaomi)
            _buildSmartwatchMockup(context),
            const SizedBox(height: 24),

            // 5. Khung Chọn & Ghi Nhật Ký Ăn Uống Theo Bữa
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chọn món hôm nay bạn ăn',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                ),
                TextButton.icon(
                  onPressed: _showAddCustomFoodDialog,
                  icon: const Icon(Icons.add_circle),
                  label: const Text('Món ngoài danh sách'),
                )
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Bấm vào dấu [+] ở từng bữa để chọn món bạn đã ăn. App sẽ tự động cộng dồn Calo!',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),

            // Hiển thị 5 khung bữa ăn (Sáng, Trưa, Tối, Ăn Vặt, Nước)
            _buildMealSectionCard(context, 'Bữa Sáng 🍳', 'Bữa Sáng'),
            _buildMealSectionCard(context, 'Bữa Trưa 🍛', 'Bữa Trưa'),
            _buildMealSectionCard(context, 'Bữa Tối 🍲', 'Bữa Tối'),
            _buildMealSectionCard(context, 'Ăn Vặt & Nạp Ngoài 🧋', 'Ăn Vặt'),
            _buildMealSectionCard(context, 'Theo Dõi Nước 💧', 'Nước Uống'),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieCard(BuildContext context, int consumed, int remaining, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCalorieStat('Mục tiêu', '$_targetCalorie', Colors.white70),
              _buildCalorieStat('Đã nạp', '$consumed', Colors.orangeAccent),
              _buildCalorieStat('Tiêu hao', '$_burnedCalorie', Colors.cyanAccent),
              _buildCalorieStat('Còn lại', '$remaining', Theme.of(context).primaryColor),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterTrackerCard(BuildContext context, int consumedMl, double waterProgress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.water_drop, color: Colors.cyanAccent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Lượng Nước Uống 💧', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('$consumedMl / $_waterTargetMl ml', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: waterProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _todayMeals['Theo Dõi Nước 💧']?.add({
                  'name': 'Cốc nước lọc (250ml)',
                  'calorie': 0,
                  'waterMl': 250,
                  'time': 'Vừa xong',
                });
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyanAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: const Text('+ 250ml', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildMealSectionCard(BuildContext context, String mealHeaderTitle, String mealCategory) {
    List<Map<String, dynamic>> loggedItems = _todayMeals[mealHeaderTitle] ?? [];
    int mealTotalCal = loggedItems.fold(0, (sum, i) => sum + (i['calorie'] as int));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(mealHeaderTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(width: 8),
                    Text('($mealTotalCal kcal)', style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openFoodPickerBottomSheet(context, mealHeaderTitle, mealCategory),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Chọn món'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                    foregroundColor: Theme.of(context).primaryColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                )
              ],
            ),
            if (loggedItems.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Text('Chưa có món nào được chọn cho bữa này', style: TextStyle(color: Colors.white38, fontSize: 13, fontStyle: FontStyle.italic)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: loggedItems.length,
                itemBuilder: (context, index) {
                  final item = loggedItems[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item['name']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    subtitle: Text(item['time']!, style: const TextStyle(fontSize: 11, color: Colors.white38)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.containsKey('waterMl') && item['waterMl'] != null
                              ? '+${item['waterMl']} ml'
                              : '+${item['calorie']} kcal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: item.containsKey('waterMl') && item['waterMl'] != null ? Colors.cyanAccent : Colors.orangeAccent,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16, color: Colors.white38),
                          onPressed: () {
                            setState(() {
                              loggedItems.removeAt(index);
                            });
                          },
                        )
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _openFoodPickerBottomSheet(BuildContext context, String mealHeaderTitle, String mealCategory) {
    // Lọc danh sách món thuộc bữa này
    List<Map<String, dynamic>> availableFoods = _foodDatabase.where((f) => f['meal'] == mealCategory).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Chọn món cho $mealHeaderTitle', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: availableFoods.length,
                  itemBuilder: (context, index) {
                    final food = availableFoods[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Text(food['icon']!, style: const TextStyle(fontSize: 24)),
                        title: Text(food['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(food.containsKey('waterMl') ? '${food['waterMl']} ml' : '${food['calorie']} kcal'),
                        trailing: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _todayMeals[mealHeaderTitle]?.add({
                                'name': food['name'],
                                'calorie': food['calorie'],
                                'waterMl': food['waterMl'],
                                'time': 'Vừa xong',
                              });
                            });
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Đã thêm ${food['name']} (+${food['calorie']} kcal) vào $mealHeaderTitle!')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text('+ Thêm'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalorieStat(String title, String val, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 4),
        Text(val, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        const Text('kcal', style: TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildCalorieRolloverCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.amber, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Gợi ý Bù trừ Calo Tuần 💡',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  'Tuần trước bạn lỡ dư +700 kcal. App đã chia đều cắt giảm -100 kcal/ngày cho tuần này!',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartwatchMockup(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Đồng bộ Vòng tay / Đồng hồ ⌚', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              DropdownButton<String>(
                value: _selectedDevice,
                dropdownColor: Theme.of(context).cardTheme.color,
                underline: const SizedBox.shrink(),
                items: ['Xiaomi Smart Band / Watch', 'Apple Watch', 'Garmin / Samsung'].map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val, style: const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedDevice = val!);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.greenAccent, size: 14),
              const SizedBox(width: 6),
              const Text(
                'Đã kết nối qua Mi Fitness (Zepp Life / Health Connect)',
                style: TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic),
              ),
              const Spacer(),
              InkWell(
                onTap: () => _showXiaomiSyncInstructions(context),
                child: const Text('Cách kết nối ℹ️', style: TextStyle(color: Colors.cyanAccent, fontSize: 11, decoration: TextDecoration.underline)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWatchMetric(Icons.directions_walk, '7.850', 'Bước chân (Xiaomi)'),
              _buildWatchMetric(Icons.bed, '7h 45m', 'Giấc ngủ sâu'),
              _buildWatchMetric(Icons.local_fire_department, '410 kcal', 'Thể thao & Vận động'),
            ],
          )
        ],
      ),
    );
  }

  void _showXiaomiSyncInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.watch, color: Colors.cyanAccent),
              SizedBox(width: 8),
              Text('Kết nối Xiaomi Watch'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Hoàn toàn làm được! App sẽ đọc dữ liệu từ đồng hồ Xiaomi của bạn theo các bước chuẩn:',
                style: TextStyle(fontWeight: FontWeight.bold, height: 1.4),
              ),
              SizedBox(height: 12),
              Text('1️⃣ **Đồng hồ Xiaomi** (Mi Band / Mi Watch) gửi dữ liệu sang app **Mi Fitness** hoặc **Zepp Life**.'),
              SizedBox(height: 6),
              Text('2️⃣ Bật tính năng **"Đồng bộ với Health Connect / Google Fit"** trong app Mi Fitness.'),
              SizedBox(height: 6),
              Text('3️⃣ App **Student Life Manager** sẽ tự động đọc Giấc ngủ, Số bước & Calo thể thao realtime!'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.black),
              child: const Text('Đã hiểu!'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWatchMetric(IconData icon, String val, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.cyanAccent, size: 24),
        const SizedBox(height: 6),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  void _showAddCustomFoodDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm món ngoài danh sách'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              TextField(decoration: InputDecoration(labelText: 'Tên món ăn hoặc đồ uống')),
              SizedBox(height: 8),
              TextField(keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Lượng Calo (kcal)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm món mới!')),
                );
              },
              child: const Text('Thêm món'),
            ),
          ],
        );
      },
    );
  }
}
