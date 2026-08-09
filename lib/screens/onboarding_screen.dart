import 'package:flutter/material.dart';
import '../utils/health_calculator.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  const OnboardingScreen({Key? key, required onCompleted})
      : onCompleted = onCompleted,
        super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Data state
  double _height = 170;
  double _weight = 65;
  int _age = 20;
  bool _isMale = true;
  String _healthCondition = 'Bình thường';
  String _weightGoal = 'maintain'; // lose, maintain, gain
  double _monthlyBudget = 3000000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Thanh tiến trình Onboarding
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: List.generate(3, (index) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 6,
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? Theme.of(context).primaryColor
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomePage(),
                  _buildBodyDataPage(),
                  _buildGoalsPage(),
                ],
              ),
            ),
            // Controls
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Quay lại', style: TextStyle(color: Colors.white54)),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < 2) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        widget.onCompleted();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _currentPage == 2 ? 'Bắt đầu trải nghiệm 🎉' : 'Tiếp tục',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.rocket_launch, size: 72, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(height: 32),
          Text(
            'Student Life Manager 🚀',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'Trợ lý thông minh giúp bạn tối ưu hóa Tài chính, Lịch trình học tập & Sức khỏe sinh viên.',
            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBodyDataPage() {
    double bmr = HealthCalculator.calculateBMR(
      weightKg: _weight,
      heightCm: _height,
      age: _age,
      isMale: _isMale,
    );
    double tdee = HealthCalculator.calculateTDEE(bmr: bmr);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chỉ số Cơ thể 🧘‍♂️',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          const Text('Dữ liệu này giúp app tự động tính toán nhu cầu Calo cho bạn.', style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Nam 👨')),
                  selected: _isMale,
                  onSelected: (val) => setState(() => _isMale = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Nữ 👩')),
                  selected: !_isMale,
                  onSelected: (val) => setState(() => _isMale = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Chiều cao: ${_height.round()} cm'),
          Slider(
            value: _height,
            min: 140,
            max: 200,
            onChanged: (val) => setState(() => _height = val),
          ),
          Text('Cân nặng: ${_weight.round()} kg'),
          Slider(
            value: _weight,
            min: 40,
            max: 120,
            onChanged: (val) => setState(() => _weight = val),
          ),
          Text('Tuổi: $_age'),
          Slider(
            value: _age.toDouble(),
            min: 16,
            max: 30,
            onChanged: (val) => setState(() => _age = val.round()),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Bệnh nền / Ghi chú sức khỏe (nếu có)',
              hintText: 'VD: Dạ dạ dày, Dị ứng hải sản...',
              border: OutlineInputBorder(),
            ),
            onChanged: (val) => _healthCondition = val,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text('BMR', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    Text('${bmr.round()} kcal', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Container(height: 24, width: 1, color: Colors.white24),
                Column(
                  children: [
                    const Text('TDEE (Vận động)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    Text('${tdee.round()} kcal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).primaryColor)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mục tiêu của Bạn 🎯',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          const Text('Tùy chỉnh để app nhắc nhở theo đúng mục tiêu của bạn.', style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 24),
          const Text('Mục tiêu cân nặng:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          RadioListTile<String>(
            title: const Text('Giảm cân (Thâm hụt calo nhẹ) 🥗'),
            value: 'lose',
            groupValue: _weightGoal,
            onChanged: (val) => setState(() => _weightGoal = val!),
          ),
          RadioListTile<String>(
            title: const Text('Giữ cân & Khỏe mạnh 💪'),
            value: 'maintain',
            groupValue: _weightGoal,
            onChanged: (val) => setState(() => _weightGoal = val!),
          ),
          RadioListTile<String>(
            title: const Text('Tăng cân / Tăng cơ 🏋️'),
            value: 'gain',
            groupValue: _weightGoal,
            onChanged: (val) => setState(() => _weightGoal = val!),
          ),
          const SizedBox(height: 24),
          const Text('Hạn mức ngân sách tiêu dùng hàng tháng:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '3.000.000 đ',
              suffixText: 'VNĐ',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
