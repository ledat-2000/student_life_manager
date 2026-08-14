import 'package:flutter/material.dart';
import '../utils/health_calculator.dart';
import '../main.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  const OnboardingScreen({Key? key, required this.onCompleted})
      : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 4; // Welcome, Currency, Body Data, Goals

  // Currency selection
  String _selectedCurrency = 'TWD'; // Default TWD vì user đang ở Đài Loan

  // Data state
  double _height = 170;
  double _weight = 65;
  int _age = 20;
  bool _isMale = true;
  String _healthCondition = 'Bình thường';
  String _weightGoal = 'maintain'; // lose, maintain, gain
  double _monthlyBudget = 30000;
  final TextEditingController _budgetController = TextEditingController(text: '30000');

  @override
  void dispose() {
    _pageController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  String get _currencySymbol => _selectedCurrency == 'VND' ? 'đ' : 'NT\$';
  String get _currencyLabel => _selectedCurrency == 'VND' ? 'VNĐ' : 'NT\$ (TWD)';
  String get _budgetHint => _selectedCurrency == 'VND' ? '3.000.000' : '30.000';

  void _onNextOrFinish() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Gọi callback để đánh dấu onboarded
      widget.onCompleted();
      // Navigate trực tiếp từ context của OnboardingScreen (LUÔN LUÔN HỢP LỆ)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigator()),
        (route) => false,
      );
    }
  }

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
                children: List.generate(_totalPages, (index) {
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
                  _buildCurrencyPage(),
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
                    onPressed: _onNextOrFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _currentPage == _totalPages - 1 ? 'Bắt đầu trải nghiệm 🎉' : 'Tiếp tục',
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
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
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

  Widget _buildCurrencyPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.currency_exchange, size: 64, color: Colors.amber),
          ),
          const SizedBox(height: 28),
          Text(
            'Bạn đang dùng loại tiền nào? 💰',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Chọn đơn vị tiền tệ phù hợp với nơi bạn đang sinh sống.',
            style: TextStyle(color: Colors.white54, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          // Lựa chọn VND
          _buildCurrencyOption(
            currencyCode: 'VND',
            flag: '🇻🇳',
            name: 'Tiền Việt Nam (VNĐ)',
            description: 'Đồng Việt Nam - ₫',
            example: 'VD: 3.000.000 đ/tháng',
          ),
          const SizedBox(height: 16),
          
          // Lựa chọn TWD
          _buildCurrencyOption(
            currencyCode: 'TWD',
            flag: '🇹🇼',
            name: 'Tiền Đài Loan (NT\$)',
            description: 'Tân Đài tệ - NT\$',
            example: 'VD: 30.000 NT\$/tháng',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyOption({
    required String currencyCode,
    required String flag,
    required String name,
    required String description,
    required String example,
  }) {
    final isSelected = _selectedCurrency == currencyCode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCurrency = currencyCode;
          if (currencyCode == 'VND') {
            _monthlyBudget = 3000000;
            _budgetController.text = '3000000';
          } else {
            _monthlyBudget = 30000;
            _budgetController.text = '30000';
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isSelected ? Theme.of(context).primaryColor : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  Text(example, style: TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: Theme.of(context).primaryColor, size: 28)
            else
              const Icon(Icons.circle_outlined, color: Colors.white24, size: 28),
          ],
        ),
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
              hintText: 'VD: Dạ dày, Dị ứng hải sản...',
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
              border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)),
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
          Text('Hạn mức ngân sách tiêu dùng hàng tháng:', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: _budgetHint,
              suffixText: _currencyLabel,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (val) {
              _monthlyBudget = double.tryParse(val) ?? 0;
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Text(_selectedCurrency == 'VND' ? '🇻🇳' : '🇹🇼', style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Đang dùng: $_currencyLabel',
                    style: const TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
