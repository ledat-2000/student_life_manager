class HealthCalculator {
  /// Tính BMR theo công thức Mifflin-St Jeor
  static double calculateBMR({
    required double weightKg,
    required double heightCm,
    required int age,
    required bool isMale,
  }) {
    if (isMale) {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }
  }

  /// Tính TDEE dựa trên mức độ vận động
  /// activityLevel: 1.2 (Ít vận động), 1.375 (Nhẹ), 1.55 (Vừa), 1.725 (Nhiều)
  static double calculateTDEE({
    required double bmr,
    double activityLevel = 1.375,
  }) {
    return bmr * activityLevel;
  }

  /// Mục tiêu Calo khuyến nghị theo mục tiêu cân nặng
  /// goalType: 'lose' (Giảm cân), 'maintain' (Giữ cân), 'gain' (Tăng cân)
  static double calculateCalorieTarget({
    required double tdee,
    required String goalType,
  }) {
    switch (goalType) {
      case 'lose':
        return tdee - 400; // Thâm hụt calo an toàn
      case 'gain':
        return tdee + 400; // Thặng dư calo an toàn
      case 'maintain':
      default:
        return tdee;
    }
  }
}
