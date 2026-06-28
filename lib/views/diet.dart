import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/treinix_header.dart';
import '../utils/streak_manager.dart';

// ─── Data Models ────────────────────────────────────────────────────────────

class FitnessGoal {
  final String label;
  final double calorieSurplusOrDeficit; // kcal added/subtracted to TDEE
  final double proteinMultiplier;       // g per kg bodyweight
  final double carbRatio;               // fraction of remaining kcal after protein
  final double fatRatio;
  const FitnessGoal({
    required this.label,
    required this.calorieSurplusOrDeficit,
    required this.proteinMultiplier,
    required this.carbRatio,
    required this.fatRatio,
  });
}

class ActivityLevel {
  final String label;
  final String subtitle;
  final double factor;
  const ActivityLevel({required this.label, required this.subtitle, required this.factor});
}

class MealEntry {
  final String name;
  final double protein; // g
  final double calories;
  final double carbs;
  final double fats;
  final double quantity; // grams
  MealEntry({required this.name, required this.protein, required this.calories, this.carbs = 0, this.fats = 0, this.quantity = 100});
}

class FoodItem {
  final String name;
  final double proteinPer100g;
  final double caloriesPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  const FoodItem({required this.name, required this.proteinPer100g, required this.caloriesPer100g, this.carbsPer100g = 0, this.fatsPer100g = 0});
}

// ─── Food Database (per 100g) ────────────────────────────────────────────────

const _foodDatabase = <FoodItem>[
  // ── Poultry ──
  FoodItem(name: 'Chicken Breast',        proteinPer100g: 31.0, caloriesPer100g: 165, carbsPer100g: 0,   fatsPer100g: 3.6),
  FoodItem(name: 'Chicken Thigh',         proteinPer100g: 26.0, caloriesPer100g: 209, carbsPer100g: 0,   fatsPer100g: 10.9),
  FoodItem(name: 'Chicken Wings',         proteinPer100g: 30.5, caloriesPer100g: 203, carbsPer100g: 0,   fatsPer100g: 8.1),
  FoodItem(name: 'Turkey Breast',         proteinPer100g: 29.0, caloriesPer100g: 135, carbsPer100g: 0,   fatsPer100g: 1.0),
  // ── Red Meat ──
  FoodItem(name: 'Beef Steak (Lean)',     proteinPer100g: 26.0, caloriesPer100g: 217, carbsPer100g: 0,   fatsPer100g: 11.0),
  FoodItem(name: 'Ground Beef (90%)',     proteinPer100g: 20.0, caloriesPer100g: 176, carbsPer100g: 0,   fatsPer100g: 10.0),
  FoodItem(name: 'Lamb Chops',            proteinPer100g: 25.0, caloriesPer100g: 294, carbsPer100g: 0,   fatsPer100g: 21.0),
  FoodItem(name: 'Pork Tenderloin',       proteinPer100g: 26.0, caloriesPer100g: 143, carbsPer100g: 0,   fatsPer100g: 3.5),
  // ── Seafood ──
  FoodItem(name: 'Salmon',                proteinPer100g: 20.0, caloriesPer100g: 208, carbsPer100g: 0,   fatsPer100g: 13.0),
  FoodItem(name: 'Tuna',                  proteinPer100g: 29.0, caloriesPer100g: 132, carbsPer100g: 0,   fatsPer100g: 1.0),
  FoodItem(name: 'Shrimp',                proteinPer100g: 24.0, caloriesPer100g: 99,  carbsPer100g: 0.2, fatsPer100g: 0.3),
  FoodItem(name: 'Tilapia',               proteinPer100g: 26.0, caloriesPer100g: 128, carbsPer100g: 0,   fatsPer100g: 2.7),
  FoodItem(name: 'Cod Fish',              proteinPer100g: 18.0, caloriesPer100g: 82,  carbsPer100g: 0,   fatsPer100g: 0.7),
  // ── Eggs & Dairy ──
  FoodItem(name: 'Whole Egg (1 large ~50g)', proteinPer100g: 13.0, caloriesPer100g: 155, carbsPer100g: 1.1, fatsPer100g: 11.0),
  FoodItem(name: 'Egg Whites',            proteinPer100g: 11.0, caloriesPer100g: 52,  carbsPer100g: 0.7, fatsPer100g: 0.2),
  FoodItem(name: 'Greek Yogurt',          proteinPer100g: 10.0, caloriesPer100g: 59,  carbsPer100g: 3.6, fatsPer100g: 0.4),
  FoodItem(name: 'Cottage Cheese',        proteinPer100g: 11.0, caloriesPer100g: 98,  carbsPer100g: 3.4, fatsPer100g: 4.3),
  FoodItem(name: 'Paneer',                proteinPer100g: 18.0, caloriesPer100g: 265, carbsPer100g: 1.2, fatsPer100g: 20.8),
  FoodItem(name: 'Milk (Whole)',          proteinPer100g: 3.2,  caloriesPer100g: 61,  carbsPer100g: 4.8, fatsPer100g: 3.3),
  FoodItem(name: 'Cheese (Cheddar)',      proteinPer100g: 25.0, caloriesPer100g: 403, carbsPer100g: 1.3, fatsPer100g: 33.0),
  FoodItem(name: 'Whey Protein Scoop (~30g)', proteinPer100g: 80.0, caloriesPer100g: 400, carbsPer100g: 10.0, fatsPer100g: 3.0),
  // ── Grains & Carbs ──
  FoodItem(name: 'White Rice (Cooked)',   proteinPer100g: 2.7,  caloriesPer100g: 130, carbsPer100g: 28.0, fatsPer100g: 0.3),
  FoodItem(name: 'Brown Rice (Cooked)',   proteinPer100g: 2.6,  caloriesPer100g: 112, carbsPer100g: 24.0, fatsPer100g: 0.9),
  FoodItem(name: 'Oats (Dry)',            proteinPer100g: 13.2, caloriesPer100g: 389, carbsPer100g: 66.0, fatsPer100g: 6.9),
  FoodItem(name: 'Bread (Whole Wheat)',   proteinPer100g: 13.0, caloriesPer100g: 247, carbsPer100g: 41.0, fatsPer100g: 3.4),
  FoodItem(name: 'Bread (White)',         proteinPer100g: 9.0,  caloriesPer100g: 265, carbsPer100g: 49.0, fatsPer100g: 3.2),
  FoodItem(name: 'Pasta (Cooked)',        proteinPer100g: 5.8,  caloriesPer100g: 131, carbsPer100g: 25.0, fatsPer100g: 1.1),
  FoodItem(name: 'Quinoa (Cooked)',       proteinPer100g: 4.4,  caloriesPer100g: 120, carbsPer100g: 21.0, fatsPer100g: 1.9),
  FoodItem(name: 'Sweet Potato',          proteinPer100g: 1.6,  caloriesPer100g: 86,  carbsPer100g: 20.0, fatsPer100g: 0.1),
  FoodItem(name: 'Potato (Boiled)',       proteinPer100g: 2.0,  caloriesPer100g: 87,  carbsPer100g: 20.0, fatsPer100g: 0.1),
  FoodItem(name: 'Roti / Chapati',        proteinPer100g: 8.0,  caloriesPer100g: 240, carbsPer100g: 45.0, fatsPer100g: 3.7),
  // ── Legumes ──
  FoodItem(name: 'Lentils (Dal, Cooked)', proteinPer100g: 9.0,  caloriesPer100g: 116, carbsPer100g: 20.0, fatsPer100g: 0.4),
  FoodItem(name: 'Chickpeas (Cooked)',    proteinPer100g: 8.9,  caloriesPer100g: 164, carbsPer100g: 27.0, fatsPer100g: 2.6),
  FoodItem(name: 'Kidney Beans (Cooked)', proteinPer100g: 8.7,  caloriesPer100g: 127, carbsPer100g: 22.0, fatsPer100g: 0.5),
  FoodItem(name: 'Tofu',                  proteinPer100g: 8.0,  caloriesPer100g: 76,  carbsPer100g: 1.9, fatsPer100g: 4.8),
  FoodItem(name: 'Soy Chunks (Dry)',      proteinPer100g: 52.0, caloriesPer100g: 345, carbsPer100g: 33.0, fatsPer100g: 0.5),
  // ── Nuts & Seeds ──
  FoodItem(name: 'Almonds',               proteinPer100g: 21.0, caloriesPer100g: 579, carbsPer100g: 22.0, fatsPer100g: 49.0),
  FoodItem(name: 'Peanuts',               proteinPer100g: 26.0, caloriesPer100g: 567, carbsPer100g: 16.0, fatsPer100g: 49.0),
  FoodItem(name: 'Peanut Butter',         proteinPer100g: 25.0, caloriesPer100g: 588, carbsPer100g: 20.0, fatsPer100g: 50.0),
  FoodItem(name: 'Walnuts',               proteinPer100g: 15.0, caloriesPer100g: 654, carbsPer100g: 14.0, fatsPer100g: 65.0),
  FoodItem(name: 'Chia Seeds',            proteinPer100g: 17.0, caloriesPer100g: 486, carbsPer100g: 42.0, fatsPer100g: 31.0),
  FoodItem(name: 'Flax Seeds',            proteinPer100g: 18.0, caloriesPer100g: 534, carbsPer100g: 29.0, fatsPer100g: 42.0),
  // ── Fruits ──
  FoodItem(name: 'Banana',                proteinPer100g: 1.1,  caloriesPer100g: 89,  carbsPer100g: 23.0, fatsPer100g: 0.3),
  FoodItem(name: 'Apple',                 proteinPer100g: 0.3,  caloriesPer100g: 52,  carbsPer100g: 14.0, fatsPer100g: 0.2),
  FoodItem(name: 'Mango',                 proteinPer100g: 0.8,  caloriesPer100g: 60,  carbsPer100g: 15.0, fatsPer100g: 0.4),
  FoodItem(name: 'Blueberries',           proteinPer100g: 0.7,  caloriesPer100g: 57,  carbsPer100g: 14.0, fatsPer100g: 0.3),
  // ── Vegetables ──
  FoodItem(name: 'Broccoli',              proteinPer100g: 2.8,  caloriesPer100g: 34,  carbsPer100g: 7.0,  fatsPer100g: 0.4),
  FoodItem(name: 'Spinach',               proteinPer100g: 2.9,  caloriesPer100g: 23,  carbsPer100g: 3.6,  fatsPer100g: 0.4),
  FoodItem(name: 'Avocado',               proteinPer100g: 2.0,  caloriesPer100g: 160, carbsPer100g: 9.0,  fatsPer100g: 15.0),
  // ── Fats & Oils ──
  FoodItem(name: 'Olive Oil (1 tbsp ~14g)', proteinPer100g: 0, caloriesPer100g: 884, carbsPer100g: 0, fatsPer100g: 100.0),
  FoodItem(name: 'Butter',                proteinPer100g: 0.9,  caloriesPer100g: 717, carbsPer100g: 0.1, fatsPer100g: 81.0),
  FoodItem(name: 'Coconut Oil',           proteinPer100g: 0,    caloriesPer100g: 862, carbsPer100g: 0,   fatsPer100g: 100.0),
  // ── Beverages & Misc ──
  FoodItem(name: 'Protein Bar (avg)',     proteinPer100g: 20.0, caloriesPer100g: 350, carbsPer100g: 40.0, fatsPer100g: 12.0),
  FoodItem(name: 'Dark Chocolate (70%)',  proteinPer100g: 7.8,  caloriesPer100g: 598, carbsPer100g: 46.0, fatsPer100g: 43.0),
  FoodItem(name: 'Honey',                 proteinPer100g: 0.3,  caloriesPer100g: 304, carbsPer100g: 82.0, fatsPer100g: 0),
  FoodItem(name: 'White Sugar',           proteinPer100g: 0,    caloriesPer100g: 387, carbsPer100g: 100.0, fatsPer100g: 0),
];

// ─── Constants ───────────────────────────────────────────────────────────────

const _goals = <FitnessGoal>[
  FitnessGoal(label: 'LEAN BULK',       calorieSurplusOrDeficit:  250, proteinMultiplier: 2.2, carbRatio: 0.50, fatRatio: 0.25),
  FitnessGoal(label: 'BULK',            calorieSurplusOrDeficit:  500, proteinMultiplier: 2.0, carbRatio: 0.55, fatRatio: 0.20),
  FitnessGoal(label: 'REGULAR FITNESS', calorieSurplusOrDeficit:    0, proteinMultiplier: 1.8, carbRatio: 0.45, fatRatio: 0.30),
  FitnessGoal(label: 'CUTTING',         calorieSurplusOrDeficit: -400, proteinMultiplier: 2.4, carbRatio: 0.35, fatRatio: 0.30),
];

const _activities = <ActivityLevel>[
  ActivityLevel(label: 'SEDENTARY',        subtitle: 'Little or no exercise',         factor: 1.2),
  ActivityLevel(label: 'LIGHTLY ACTIVE',   subtitle: '1-3 sessions / week',            factor: 1.375),
  ActivityLevel(label: 'MODERATELY ACTIVE',subtitle: '3-5 sessions / week',            factor: 1.55),
  ActivityLevel(label: 'VERY ACTIVE',      subtitle: '6-7 sessions / week',            factor: 1.725),
  ActivityLevel(label: 'SUPER ACTIVE',     subtitle: 'Athlete / physical job',         factor: 1.9),
];

const _kRed   = Color(0xFFFF2B2B);
const _kCard  = Color(0xFF07080D);
const _kBorder= Color(0xFF1E1E24);
const _kField = Color(0xFF17181D);
const _kGrey  = Color(0xFF85858F);

// ─── Screen ──────────────────────────────────────────────────────────────────

class DietScreen extends StatefulWidget {
  const DietScreen({super.key});
  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {

  // Parameters
  final _weightCtrl = TextEditingController(text: '85');
  final _heightCtrl = TextEditingController(text: '188');
  final _ageCtrl    = TextEditingController(text: '28');
  String _gender    = 'MALE';
  int    _goalIdx   = 0;
  int    _actIdx    = 3;

  // Computed targets
  double _targetCalories = 0;
  double _targetProtein  = 0;
  double _targetCarbs    = 0;
  double _targetFats     = 0;

  // Meal tracker
  final _mealNameCtrl    = TextEditingController();
  final _mealProteinCtrl = TextEditingController();
  final _mealCalCtrl     = TextEditingController();
  final _mealQtyCtrl     = TextEditingController(text: '100');
  final List<MealEntry> _meals = [];
  List<FoodItem> _suggestions = [];
  FoodItem? _selectedFood;
  bool _showSuggestions = false;

  // Water intake
  double _waterIntakeLiters = 0.0;
  double _waterGoalLiters   = 3.0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    _mealNameCtrl.dispose();
    _mealProteinCtrl.dispose();
    _mealCalCtrl.dispose();
    _mealQtyCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final w = double.tryParse(_weightCtrl.text) ?? 85;
    final h = double.tryParse(_heightCtrl.text) ?? 188;
    final a = double.tryParse(_ageCtrl.text)    ?? 28;

    // Mifflin-St Jeor BMR
    double bmr = _gender == 'MALE'
        ? 10 * w + 6.25 * h - 5 * a + 5
        : 10 * w + 6.25 * h - 5 * a - 161;

    final tdee = bmr * _activities[_actIdx].factor;
    final goal = _goals[_goalIdx];
    final totalCal = tdee + goal.calorieSurplusOrDeficit;

    final protein = w * goal.proteinMultiplier;          // g
    final proteinCal = protein * 4;

    final remainingCal = totalCal - proteinCal;
    final carbs = (remainingCal * goal.carbRatio) / 4;   // g
    final fats  = (remainingCal * goal.fatRatio)  / 9;   // g

    setState(() {
      _targetCalories = totalCal.clamp(1000, 6000);
      _targetProtein  = protein.clamp(50, 500);
      _targetCarbs    = carbs.clamp(50, 800);
      _targetFats     = fats.clamp(20, 300);
    });
  }

  void _onFoodSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() { _suggestions = []; _showSuggestions = false; _selectedFood = null; });
      _mealProteinCtrl.clear();
      _mealCalCtrl.clear();
      return;
    }
    final q = query.toLowerCase();
    final matches = _foodDatabase.where((f) => f.name.toLowerCase().contains(q)).toList();
    setState(() {
      _suggestions = matches;
      _showSuggestions = matches.isNotEmpty;
      _selectedFood = null;
    });
    // If exact match, auto-select
    final exact = matches.where((f) => f.name.toLowerCase() == q).toList();
    if (exact.isNotEmpty) {
      _selectFood(exact.first);
    }
  }

  void _selectFood(FoodItem food) {
    final qty = double.tryParse(_mealQtyCtrl.text) ?? 100;
    final factor = qty / 100.0;
    setState(() {
      _selectedFood = food;
      _showSuggestions = false;
      _mealNameCtrl.text = food.name;
      _mealNameCtrl.selection = TextSelection.fromPosition(TextPosition(offset: food.name.length));
      _mealProteinCtrl.text = (food.proteinPer100g * factor).toStringAsFixed(1);
      _mealCalCtrl.text = (food.caloriesPer100g * factor).toStringAsFixed(0);
    });
  }

  void _onQtyChanged(String _) {
    if (_selectedFood != null) {
      final qty = double.tryParse(_mealQtyCtrl.text) ?? 100;
      final factor = qty / 100.0;
      setState(() {
        _mealProteinCtrl.text = (_selectedFood!.proteinPer100g * factor).toStringAsFixed(1);
        _mealCalCtrl.text = (_selectedFood!.caloriesPer100g * factor).toStringAsFixed(0);
      });
    }
  }

  void _addMeal() {
    final name    = _mealNameCtrl.text.trim();
    final protein = double.tryParse(_mealProteinCtrl.text) ?? 0;
    final cal     = double.tryParse(_mealCalCtrl.text)     ?? 0;
    final qty     = double.tryParse(_mealQtyCtrl.text)     ?? 100;
    if (name.isEmpty) return;
    if (protein == 0 && cal == 0) return;

    double carbs = 0, fats = 0;
    if (_selectedFood != null) {
      final factor = qty / 100.0;
      carbs = _selectedFood!.carbsPer100g * factor;
      fats  = _selectedFood!.fatsPer100g * factor;
    }

    setState(() {
      _meals.add(MealEntry(name: name, protein: protein, calories: cal, carbs: carbs, fats: fats, quantity: qty));
    });
    
    StreakManager.checkDietGoal(_totalMealCal, _targetCalories);
    
    _mealNameCtrl.clear();
    _mealProteinCtrl.clear();
    _mealCalCtrl.clear();
    _mealQtyCtrl.text = '100';
    _selectedFood = null;
    _suggestions = [];
    _showSuggestions = false;
  }

  void _removeMeal(int i) {
    setState(() => _meals.removeAt(i));
    StreakManager.checkDietGoal(_totalMealCal, _targetCalories);
  }

  double get _totalMealCal     => _meals.fold(0.0, (s, e) => s + e.calories);
  double get _totalMealProtein => _meals.fold(0.0, (s, e) => s + e.protein);
  double get _totalMealCarbs   => _meals.fold(0.0, (s, e) => s + e.carbs);
  double get _totalMealFats    => _meals.fold(0.0, (s, e) => s + e.fats);

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: const TreinixBottomNav(currentIndex: 2),
      body: SafeArea(
        child: Column(
          children: [
            const TreinixHeader(),
            Container(height: 1, color: _kBorder),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPageTitle(),
                    const SizedBox(height: 24),
                    _buildSummaryCards(),
                    const SizedBox(height: 24),
                    _buildMacroCard(),
                    const SizedBox(height: 24),
                    _buildParametersCard(),
                    const SizedBox(height: 24),
                    _buildMealTrackerCard(),
                    const SizedBox(height: 24),
                    _buildWaterIntakeCard(),
                    const SizedBox(height: 24),
                    _buildProTip(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Page title ───────────────────────────────────────────────────────────

  Widget _buildPageTitle() {
    final w = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "DIET\nCALCULATOR",
          style: TextStyle(
            color: Colors.white,
            fontSize: (w * 0.08).clamp(24.0, 36.0),
            fontWeight: FontWeight.w900,
            height: 1.1,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "ELITE PERFORMANCE MACRO-TRACKING SYSTEM",
          style: TextStyle(color: _kGrey, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
      ],
    );
  }

  // ─── Summary (top two) cards ──────────────────────────────────────────────

  Widget _buildSummaryCards() {
    final consumed = _totalMealCal;
    final left     = (_targetCalories - consumed).clamp(0, _targetCalories);
    final progress = _targetCalories > 0 ? (consumed / _targetCalories).clamp(0.0, 1.0) : 0.0;
    final goal     = _goals[_goalIdx];
    final w = MediaQuery.of(context).size.width;

    return Row(
      children: [
        // ── Daily Target card ──────────────────────────────────────────────
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: _card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("DAILY TARGET", style: TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 12),
                Text(
                  _targetCalories.toStringAsFixed(0),
                  style: TextStyle(fontSize: (w * 0.07).clamp(24.0, 32.0), color: Colors.white, fontWeight: FontWeight.w900),
                ),
                const Text("kcal", style: TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: progress,
                  color: _kRed,
                  backgroundColor: const Color(0xFF30313A),
                  minHeight: 4,
                ),
                const SizedBox(height: 10),
                Text("${consumed.toStringAsFixed(0)} consumed", style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700)),
                Text("${left.toStringAsFixed(0)} left", style: const TextStyle(color: _kRed, fontSize: 11, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        // ── Current Goal card ──────────────────────────────────────────────
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: _card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("CURRENT GOAL", style: TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 12),
                Text(
                  goal.label,
                  style: TextStyle(fontSize: (w * 0.04).clamp(14.0, 18.0), color: Colors.white, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Text(
                  goal.calorieSurplusOrDeficit >= 0
                      ? "+${goal.calorieSurplusOrDeficit.toStringAsFixed(0)} KCAL SURPLUS"
                      : "${goal.calorieSurplusOrDeficit.toStringAsFixed(0)} KCAL DEFICIT",
                  style: const TextStyle(color: _kRed, fontSize: 11, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                _miniMacroChip("PRO", "${_targetProtein.toStringAsFixed(0)}g"),
                const SizedBox(height: 6),
                _miniMacroChip("CARB", "${_targetCarbs.toStringAsFixed(0)}g"),
                const SizedBox(height: 6),
                _miniMacroChip("FAT", "${_targetFats.toStringAsFixed(0)}g"),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _miniMacroChip(String label, String value) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
        const SizedBox(width: 6),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
      ],
    );
  }

  // ─── Macro distribution card ──────────────────────────────────────────────

  Widget _buildMacroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("MACRO DISTRIBUTION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            "BASED ON ${_goals[_goalIdx].label} GOAL • ${_activities[_actIdx].label}",
            style: const TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          _macroBar("PROTEIN", _totalMealProtein, _targetProtein, "g"),
          _macroBar("CALORIES", _totalMealCal, _targetCalories, "kcal"),
          _macroBar("CARBS", 0, _targetCarbs, "g"),
          _macroBar("FATS", 0, _targetFats, "g"),
        ],
      ),
    );
  }

  Widget _macroBar(String label, double value, double max, String unit) {
    final progress = max > 0 ? (value / max).clamp(0.0, 1.0) : 0.0;
    final over = value > max && max > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text(
              "${value.toStringAsFixed(0)} / ${max.toStringAsFixed(0)} $unit",
              style: TextStyle(color: over ? _kRed : const Color(0xFFAAAAAA), fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          color: over ? Colors.orange : _kRed,
          backgroundColor: const Color(0xFF30313A),
          minHeight: 5,
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  // ─── Adjust Parameters card ───────────────────────────────────────────────

  Widget _buildParametersCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ADJUST PARAMETERS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
          const SizedBox(height: 20),

          // Weight & Height in a row
          Row(
            children: [
              Expanded(child: _numField("WEIGHT (KG)", _weightCtrl, "85")),
              const SizedBox(width: 12),
              Expanded(child: _numField("HEIGHT (CM)", _heightCtrl, "188")),
            ],
          ),

          // Age & Gender in a row
          Row(
            children: [
              Expanded(child: _numField("AGE", _ageCtrl, "28")),
              const SizedBox(width: 12),
              Expanded(child: _genderToggle()),
            ],
          ),

          // Fitness Goal dropdown
          _dropdownSection<FitnessGoal>(
            label: "FITNESS GOAL",
            value: _goals[_goalIdx],
            items: _goals,
            itemLabel: (g) => g.label,
            onChanged: (g) {
              _goalIdx = _goals.indexOf(g!);
              _calculate();
            },
          ),
          const SizedBox(height: 16),

          // Activity Level dropdown
          _dropdownSection<ActivityLevel>(
            label: "ACTIVITY LEVEL",
            value: _activities[_actIdx],
            items: _activities,
            itemLabel: (a) => a.label,
            onChanged: (a) {
              _actIdx = _activities.indexOf(a!);
              _calculate();
            },
            subtitle: (a) => a.subtitle,
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
              onPressed: _calculate,
              child: const Text(
                "RECALCULATE PERFORMANCE DATA",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _kGrey),
            filled: true,
            fillColor: _kField,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: _kRed)),
          ),
          onChanged: (_) => _calculate(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _genderToggle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("GENDER", style: TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 8),
        Row(
          children: ['MALE', 'FEMALE'].map((g) {
            final sel = g == _gender;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() { _gender = g; _calculate(); }),
                child: Container(
                  margin: g == 'MALE' ? const EdgeInsets.only(right: 6) : const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: sel ? _kRed : _kField,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: sel ? _kRed : const Color(0xFF30313A)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    g == 'MALE' ? '♂' : '♀',
                    style: TextStyle(color: sel ? Colors.white : _kGrey, fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _dropdownSection<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
    String Function(T)? subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _kField,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFF30313A)),
          ),
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            dropdownColor: const Color(0xFF17181D),
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: _kGrey),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
            items: items.map((item) {
              return DropdownMenuItem<T>(
                value: item,
                child: subtitle != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(itemLabel(item), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                          Text(subtitle(item),  style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      )
                    : Text(itemLabel(item)),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  // ─── Meal Tracker card ───────────────────────────────────────────────────

  Widget _buildMealTrackerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant_menu, color: _kRed, size: 22),
              const SizedBox(width: 10),
              const Expanded(
                child: Text("TODAY'S MEAL LOG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF300000), borderRadius: BorderRadius.circular(20)),
                child: Text("${_meals.length} meals", style: const TextStyle(color: _kRed, fontSize: 11, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Food name search with auto-suggest ──────────────────────────
          const Text("SEARCH FOOD", style: TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 6),
          TextField(
            controller: _mealNameCtrl,
            keyboardType: TextInputType.text,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Type food name... e.g. chicken, rice, egg',
              hintStyle: const TextStyle(color: _kGrey, fontSize: 12),
              prefixIcon: const Icon(Icons.search, color: _kGrey, size: 20),
              suffixIcon: _mealNameCtrl.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () => setState(() {
                        _mealNameCtrl.clear();
                        _mealProteinCtrl.clear();
                        _mealCalCtrl.clear();
                        _selectedFood = null;
                        _suggestions = [];
                        _showSuggestions = false;
                      }),
                      child: const Icon(Icons.close, color: _kGrey, size: 18),
                    )
                  : null,
              filled: true,
              fillColor: _kField,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: _kRed)),
            ),
            onChanged: _onFoodSearch,
          ),
          const SizedBox(height: 4),

          // ── Suggestion list ────────────────────────────────────────────
          if (_showSuggestions && _suggestions.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF0F0F15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF30313A)),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _suggestions.length,
                itemBuilder: (ctx, i) {
                  final food = _suggestions[i];
                  return InkWell(
                    onTap: () => _selectFood(food),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        border: i < _suggestions.length - 1
                            ? const Border(bottom: BorderSide(color: Color(0xFF1E1E24)))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(food.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(
                                  '${food.proteinPer100g.toStringAsFixed(1)}g protein  •  ${food.caloriesPer100g.toStringAsFixed(0)} kcal  (per 100g)',
                                  style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.add_circle, color: _kRed, size: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          // ── Selected food preview ──────────────────────────────────────
          if (_selectedFood != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF120800),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF302000)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Color(0xFF00C853), size: 16),
                      const SizedBox(width: 8),
                      Text(_selectedFood!.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _nutChip('🥩', 'P', '${_mealProteinCtrl.text}g'),
                      const SizedBox(width: 8),
                      _nutChip('🔥', 'C', '${_mealCalCtrl.text} kcal'),
                      const SizedBox(width: 8),
                      _nutChip('🍞', 'Carb', '${(_selectedFood!.carbsPer100g * (double.tryParse(_mealQtyCtrl.text) ?? 100) / 100).toStringAsFixed(1)}g'),
                      const SizedBox(width: 8),
                      _nutChip('🧈', 'Fat', '${(_selectedFood!.fatsPer100g * (double.tryParse(_mealQtyCtrl.text) ?? 100) / 100).toStringAsFixed(1)}g'),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // ── Quantity, Protein, Calories row ─────────────────────────────
          Row(
            children: [
              Expanded(child: _mealNumField("QTY (g)", _mealQtyCtrl, "100", onChanged: _onQtyChanged)),
              const SizedBox(width: 10),
              Expanded(child: _mealNumField("PROTEIN (g)", _mealProteinCtrl, "—")),
              const SizedBox(width: 10),
              Expanded(child: _mealNumField("CALORIES", _mealCalCtrl, "—")),
            ],
          ),
          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text("ADD TO LOG", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedFood != null || _mealNameCtrl.text.trim().isNotEmpty ? _kRed : const Color(0xFF30313A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
              onPressed: _addMeal,
            ),
          ),

          if (_meals.isNotEmpty) ...[
            const SizedBox(height: 24),
            Container(height: 1, color: _kBorder),
            const SizedBox(height: 16),
            const Text("LOGGED MEALS", style: TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 12),
            ..._meals.asMap().entries.map((e) => _mealTile(e.key, e.value)),
            const SizedBox(height: 16),
            Container(height: 1, color: _kBorder),
            const SizedBox(height: 16),

            // ── Running total ───────────────────────────────────────────
            Row(
              children: [
                Expanded(child: _totalChip("TOTAL PROTEIN", "${_totalMealProtein.toStringAsFixed(1)}g", "/ ${_targetProtein.toStringAsFixed(0)}g")),
                const SizedBox(width: 12),
                Expanded(child: _totalChip("TOTAL CALORIES", "${_totalMealCal.toStringAsFixed(0)} kcal", "/ ${_targetCalories.toStringAsFixed(0)} kcal")),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _totalChip("TOTAL CARBS", "${_totalMealCarbs.toStringAsFixed(1)}g", "/ ${_targetCarbs.toStringAsFixed(0)}g")),
                const SizedBox(width: 12),
                Expanded(child: _totalChip("TOTAL FATS", "${_totalMealFats.toStringAsFixed(1)}g", "/ ${_targetFats.toStringAsFixed(0)}g")),
              ],
            ),
          ],

          if (_meals.isEmpty) ...[
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  const Icon(Icons.no_meals_outlined, color: _kGrey, size: 40),
                  const SizedBox(height: 8),
                  const Text("No meals logged yet.\nSearch a food above to get started.", textAlign: TextAlign.center, style: TextStyle(color: _kGrey, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _nutChip(String emoji, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: _kGrey, fontSize: 9, fontWeight: FontWeight.w900)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  Widget _mealNumField(String label, TextEditingController ctrl, String hint, {void Function(String)? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _kGrey, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _kGrey, fontSize: 12),
            filled: true,
            fillColor: _kField,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF30313A))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: _kRed)),
          ),
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _mealTile(int index, MealEntry meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: const Color(0xFF1A0000), borderRadius: BorderRadius.circular(6)),
            alignment: Alignment.center,
            child: Text("${index + 1}", style: const TextStyle(color: _kRed, fontWeight: FontWeight.w900, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 2),
                Text('${meal.quantity.toStringAsFixed(0)}g serving', style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    _tagChip("${meal.protein.toStringAsFixed(1)}g protein"),
                    _tagChip("${meal.calories.toStringAsFixed(0)} kcal"),
                    if (meal.carbs > 0) _tagChip("${meal.carbs.toStringAsFixed(1)}g carbs"),
                    if (meal.fats > 0) _tagChip("${meal.fats.toStringAsFixed(1)}g fats"),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _removeMeal(index),
            child: const Icon(Icons.close, color: _kGrey, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  Widget _totalChip(String label, String value, String target) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF120000),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF300000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
          Text(target, style: const TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  // ─── Water Intake ────────────────────────────────────────────────────────

  Widget _buildWaterIntakeCard() {
    final progress = _waterGoalLiters > 0
        ? (_waterIntakeLiters / _waterGoalLiters).clamp(0.0, 1.0)
        : 0.0;
    final bool goalMet = progress >= 1.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kField,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: goalMet ? const Color(0xFF00BFFF) : _kBorder,
          width: 1.4,
        ),
        boxShadow: goalMet
            ? [const BoxShadow(color: Color(0x2200BFFF), blurRadius: 18, spreadRadius: 2)]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('💧', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 10),
                  Text(
                    'WATER INTAKE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _showWaterGoalEditor,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2028),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.edit, color: Color(0xFF8B8B96), size: 13),
                      const SizedBox(width: 6),
                      Text(
                        'GOAL: ${_waterGoalLiters.toStringAsFixed(1)} L',
                        style: const TextStyle(
                          color: Color(0xFF8B8B96),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Progress bar
          Stack(
            children: [
              Container(
                height: 12,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) => AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  height: 12,
                  width: constraints.maxWidth * progress,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0055CC), Color(0xFF00BFFF)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00BFFF).withOpacity(0.45),
                        blurRadius: 8,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Amount row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: _waterIntakeLiters.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Color(0xFF00BFFF),
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(
                      text: ' / ${_waterGoalLiters.toStringAsFixed(1)} L',
                      style: const TextStyle(
                        color: Color(0xFF8B8B96),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (goalMet)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00BFFF).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00BFFF), width: 1),
                  ),
                  child: const Text(
                    '🎯 GOAL MET',
                    style: TextStyle(
                      color: Color(0xFF00BFFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Intake buttons
          Row(
            children: [
              Expanded(
                child: _WaterButton(
                  label: '- 250 mL',
                  bgColor: const Color(0xFF1A0A0A),
                  borderColor: const Color(0xFF3D2020),
                  textColor: const Color(0xFFFF6B6B),
                  onTap: () {
                    setState(() {
                      _waterIntakeLiters =
                          (_waterIntakeLiters - 0.25).clamp(0.0, 99.0);
                    });
                    StreakManager.checkWaterGoal(
                        _waterIntakeLiters, _waterGoalLiters);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _WaterButton(
                  label: '+ 250 mL',
                  bgColor: const Color(0xFF0A1525),
                  borderColor: const Color(0xFF003A80),
                  textColor: const Color(0xFF00BFFF),
                  onTap: () {
                    setState(() {
                      _waterIntakeLiters =
                          (_waterIntakeLiters + 0.25).clamp(0.0, 99.0);
                    });
                    StreakManager.checkWaterGoal(
                        _waterIntakeLiters, _waterGoalLiters);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _WaterButton(
                  label: '+ 500 mL',
                  bgColor: const Color(0xFF0A1A2E),
                  borderColor: const Color(0xFF0055B0),
                  textColor: const Color(0xFF5BC8FF),
                  onTap: () {
                    setState(() {
                      _waterIntakeLiters =
                          (_waterIntakeLiters + 0.5).clamp(0.0, 99.0);
                    });
                    StreakManager.checkWaterGoal(
                        _waterIntakeLiters, _waterGoalLiters);
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Reset
          GestureDetector(
            onTap: () => setState(() => _waterIntakeLiters = 0.0),
            child: const Center(
              child: Text(
                'RESET',
                style: TextStyle(
                  color: Color(0xFF404050),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showWaterGoalEditor() {
    final ctrl = TextEditingController(
        text: _waterGoalLiters.toStringAsFixed(1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _kField,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'SET WATER GOAL',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 15,
            letterSpacing: 1.2,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily water intake goal (Liters)',
              style: TextStyle(color: Color(0xFF8B8B96), fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
              ],
              autofocus: true,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
              decoration: InputDecoration(
                suffix: const Text('L',
                    style: TextStyle(color: Color(0xFF00BFFF))),
                filled: true,
                fillColor: const Color(0xFF1E1E2C),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL',
                style: TextStyle(color: Color(0xFF6B6B78))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BFFF),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final v = double.tryParse(ctrl.text);
              if (v != null && v > 0) {
                setState(() => _waterGoalLiters = v);
                StreakManager.checkWaterGoal(
                    _waterIntakeLiters, _waterGoalLiters);
              }
              Navigator.pop(ctx);
            },
            child: const Text('SAVE',
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  // ─── Pro Tip ──────────────────────────────────────────────────────────────

  Widget _buildProTip() {
    final tips = [
      "Prioritize 40g protein in your post-workout window.",
      "Stay hydrated — drink at least 3L of water daily.",
      "Spread meals every 3-4 hours for optimal muscle protein synthesis.",
      "Track your food consistently for 7 days to see real trends.",
    ];
    final tip = tips[DateTime.now().weekday % tips.length];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF120000),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF300000)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: _kRed, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("MEAL PREP PRO-TIP", style: TextStyle(color: _kRed, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(tip, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  BoxDecoration _card() => BoxDecoration(
    color: _kCard,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: _kBorder),
  );
}

// ─── Water Button Helper ──────────────────────────────────────────────────

class _WaterButton extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onTap;

  const _WaterButton({
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}