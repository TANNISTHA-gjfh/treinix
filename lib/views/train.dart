import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/treinix_header.dart';
import '../utils/streak_manager.dart';
import 'dart:async';
import 'dart:math';

// ─── Data Models ─────────────────────────────────────────────────────────────

class WorkoutDay {
  String name;
  String detail;
  String tag; // 'POWER', 'REST', or ''
  WorkoutDay({required this.name, required this.detail, this.tag = ''});
}

class ExerciseItem {
  String name;
  String sets;
  ExerciseItem({required this.name, required this.sets});
}

const _kDayNames = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const _kRed    = Color(0xFFFF2B2B);
const _kCard   = Color(0xFF17181D);
const _kBorder = Color(0xFF30313A);
const _kGrey   = Color(0xFF8B8B96);

// ─── Screen ──────────────────────────────────────────────────────────────────

class TrainScreen extends StatefulWidget {
  const TrainScreen({super.key});
  @override
  State<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends State<TrainScreen> {
  // Login timestamp loaded from SharedPreferences — persists across restarts
  DateTime _loginTime = DateTime.now();
  TimeOfDay _gymTime = const TimeOfDay(hour: 17, minute: 0); // default 5 PM
  Timer? _timer;

  int _stepGoal    = 10000;
  int _currentSteps = 0;  // starts at 0, counts up via simulated detection
  final _rng = Random();

  // Weekly schedule: index 0 = Monday … 6 = Sunday
  late List<WorkoutDay> _weekSchedule;

  // Exercises for today's workout
  late List<ExerciseItem> _exercises;

  int get _todayIndex => DateTime.now().weekday - 1; // 0–6
  WorkoutDay get _todayWorkout => _weekSchedule[_todayIndex];

  // ── Init ──────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    _weekSchedule = [
      WorkoutDay(name: 'CHEST & TRICEPS',          detail: '8 Exercises • 75 Mins',   tag: ''),
      WorkoutDay(name: 'BACK & BICEPS',             detail: '6 Exercises • 60 Mins',   tag: ''),
      WorkoutDay(name: 'ACTIVE RECOVERY',           detail: 'Mobility • 30 Mins',      tag: 'REST'),
      WorkoutDay(name: 'LEGS & CORE OBLITERATION', detail: '7 Exercises • 80 Mins',   tag: 'POWER'),
      WorkoutDay(name: 'SHOULDERS & ARMS',          detail: '6 Exercises • 65 Mins',   tag: ''),
      WorkoutDay(name: 'HIIT & CARDIO',             detail: '5 Exercises • 45 Mins',   tag: ''),
      WorkoutDay(name: 'REST DAY',                  detail: 'Recovery • Full Rest',    tag: 'REST'),
    ];

    _exercises = [
      ExerciseItem(name: 'Bench Press',                  sets: '4 × 8-10'),
      ExerciseItem(name: 'Incline Dumbbell Press',       sets: '3 × 10-12'),
      ExerciseItem(name: 'Cable Flyes',                  sets: '3 × 12-15'),
      ExerciseItem(name: 'Dips',                         sets: '3 × Failure'),
      ExerciseItem(name: 'Tricep Pushdown',              sets: '4 × 12'),
      ExerciseItem(name: 'Overhead Tricep Extension',    sets: '3 × 10'),
    ];

    // Load persisted login time, then start timers
    _loadLoginTime();

    StreakManager.init().then((_) {
      _checkWorkoutPopup();
      StreakManager.checkStepGoal(_currentSteps, _stepGoal);
    });
  }

  Future<void> _loadLoginTime() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMs = prefs.getInt('loginTimestampMs');
    if (savedMs != null) {
      _loginTime = DateTime.fromMillisecondsSinceEpoch(savedMs);
    } else {
      // Fallback: treat now as login time and persist it
      _loginTime = DateTime.now();
      await prefs.setInt('loginTimestampMs', _loginTime.millisecondsSinceEpoch);
    }

    // Load gym time
    final savedHour = prefs.getInt('gymTimeHour');
    final savedMinute = prefs.getInt('gymTimeMinute');
    if (savedHour != null && savedMinute != null) {
      _gymTime = TimeOfDay(hour: savedHour, minute: savedMinute);
    }

    // Load saved step count for today
    final today = DateTime.now();
    final savedStepDate = prefs.getString('stepDate') ?? '';
    final todayStr = '${today.year}-${today.month}-${today.day}';
    if (savedStepDate == todayStr) {
      _currentSteps = prefs.getInt('stepCount') ?? 0;
    } else {
      // New day — reset steps
      _currentSteps = 0;
      await prefs.setInt('stepCount', 0);
      await prefs.setString('stepDate', todayStr);
    }

    if (!mounted) return;
    setState(() {});

    // 1-second tick: update timer display + simulate step detection
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      // Simulate ~1-3 steps every 2-4 seconds (realistic walking pace)
      final shouldStep = _rng.nextInt(4) < 3; // 75% chance per second
      if (shouldStep) {
        final steps = _rng.nextInt(3) + 1;
        _currentSteps += steps;
        final p = await SharedPreferences.getInstance();
        await p.setInt('stepCount', _currentSteps);
      }
      if (mounted) setState(() {});
    });
  }

  // ── Workout Popup ─────────────────────────────────────────────────────────

  void _checkWorkoutPopup() async {
    if (!mounted) return;
    final bool shouldShow = await StreakManager.shouldShowWorkoutPopup();
    if (shouldShow && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF17181D),
          title: const Text('WORKOUT CHECK',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: const Text('Dude do you done your workout today?',
              style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () async {
                await StreakManager.markWorkoutPopupShown();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('NO', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _kRed),
              onPressed: () async {
                await StreakManager.markWorkoutPopupShown();
                await StreakManager.markWorkoutDone();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('YES',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration get _remaining {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, _gymTime.hour, _gymTime.minute);
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    return target.difference(now);
  }

  // ── Edit Gym Time ─────────────────────────────────────────────────────────

  void _editGymTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _gymTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFF1010),
              onPrimary: Colors.white,
              surface: Color(0xFF17181D),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _gymTime = picked;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('gymTimeHour', picked.hour);
      await prefs.setInt('gymTimeMinute', picked.minute);
    }
  }

  // ── Step Goal Dialog ──────────────────────────────────────────────────────

  void _editStepGoal() {
    final ctrl = TextEditingController(text: _stepGoal.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF17181D),
        title: const Text('Set Step Goal',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'e.g., 10000',
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.red)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.red)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final newGoal = int.tryParse(ctrl.text);
              if (newGoal != null && newGoal > 0) {
                setState(() => _stepGoal = newGoal);
                StreakManager.checkStepGoal(_currentSteps, _stepGoal);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Exercise Sheet ────────────────────────────────────────────────────────

  void _openExerciseSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ExerciseSheet(
        workoutName: _todayWorkout.name,
        exercises: _exercises,
        onChanged: () => setState(() {}),
      ),
    );
  }

  // ── Schedule Edit Dialog ──────────────────────────────────────────────────

  void _editScheduleDay(int dayIndex) {
    final day = _weekSchedule[dayIndex];
    final nameCtrl   = TextEditingController(text: day.name);
    final detailCtrl = TextEditingController(text: day.detail);
    String selectedTag = day.tag;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDS) => AlertDialog(
          backgroundColor: const Color(0xFF17181D),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          title: Text(
            'EDIT ${_kDayNames[dayIndex]}',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
                letterSpacing: 1.2),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'Workout Name',
                  labelStyle: TextStyle(color: _kGrey),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: _kBorder)),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: _kRed)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailCtrl,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'Details (e.g. 8 Exercises • 75 Mins)',
                  labelStyle: TextStyle(color: _kGrey),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: _kBorder)),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: _kRed)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Tag:',
                      style: TextStyle(
                          color: _kGrey, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 12),
                  ...['', 'POWER', 'REST'].map((tag) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag.isEmpty ? 'NONE' : tag),
                      selected: selectedTag == tag,
                      onSelected: (_) =>
                          setDS(() => selectedTag = tag),
                      selectedColor: _kRed,
                      backgroundColor: const Color(0xFF24252D),
                      labelStyle: TextStyle(
                        color: selectedTag == tag
                            ? Colors.white
                            : _kGrey,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL',
                  style: TextStyle(color: _kGrey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kRed,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                setState(() {
                  _weekSchedule[dayIndex].name =
                      nameCtrl.text.trim().toUpperCase();
                  _weekSchedule[dayIndex].detail =
                      detailCtrl.text.trim();
                  _weekSchedule[dayIndex].tag = selectedTag;
                });
                Navigator.pop(ctx);
              },
              child: const Text('SAVE',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final d1 = (_todayIndex + 1) % 7;
    final d2 = (_todayIndex + 2) % 7;
    final d3 = (_todayIndex + 3) % 7;

    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: const TreinixBottomNav(currentIndex: 0),
      body: SafeArea(
        child: Column(
          children: [
            const TreinixHeader(),
            Container(height: 1, color: const Color(0xFF1E1E24)),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CountdownCard(
                      remaining: _remaining,
                      onEditGymTime: _editGymTime,
                    ),
                    const SizedBox(height: 28),
                    _ProtocolHeader(
                      dayName: _kDayNames[_todayIndex],
                      workout: _todayWorkout,
                    ),
                    const SizedBox(height: 16),
                    _WorkoutCard(
                      workout: _todayWorkout,
                      onTap: _openExerciseSheet,
                    ),
                    // ← START WORKOUT button removed
                    const SizedBox(height: 24),
                    _StepCountCard(
                      currentSteps: _currentSteps,
                      stepGoal: _stepGoal,
                      onEditGoal: _editStepGoal,
                    ),
                    const SizedBox(height: 32),
                    const _SectionTitle(title: 'UPCOMING SCHEDULE'),
                    const SizedBox(height: 16),
                    _UpcomingRow(
                      day1Index: d1,
                      day2Index: d2,
                      schedule: _weekSchedule,
                      onEdit: _editScheduleDay,
                    ),
                    const SizedBox(height: 16),
                    _NextBigCard(
                      dayIndex: d3,
                      workout: _weekSchedule[d3],
                      onEdit: _editScheduleDay,
                    ),
                    const SizedBox(height: 22),
                    const _StreakCard(),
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
}

// ─── Exercise Bottom Sheet ────────────────────────────────────────────────────

class _ExerciseSheet extends StatefulWidget {
  final String workoutName;
  final List<ExerciseItem> exercises;
  final VoidCallback onChanged;

  const _ExerciseSheet({
    required this.workoutName,
    required this.exercises,
    required this.onChanged,
  });

  @override
  State<_ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends State<_ExerciseSheet> {

  void _showExerciseDialog({int? editIndex}) {
    final isEdit = editIndex != null;
    final nameCtrl = TextEditingController(
        text: isEdit ? widget.exercises[editIndex].name : '');
    final setsCtrl = TextEditingController(
        text: isEdit ? widget.exercises[editIndex].sets : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17181D),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          isEdit ? 'EDIT EXERCISE' : 'ADD EXERCISE',
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 15,
              letterSpacing: 1),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'Exercise Name',
                labelStyle: TextStyle(color: _kGrey),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: _kBorder)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: _kRed)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: setsCtrl,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'Sets × Reps  (e.g. 4 × 8-10)',
                labelStyle: TextStyle(color: _kGrey),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: _kBorder)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: _kRed)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL',
                style: TextStyle(color: _kGrey)),
          ),
          if (isEdit)
            TextButton(
              onPressed: () {
                setState(() => widget.exercises.removeAt(editIndex));
                widget.onChanged();
                Navigator.pop(ctx);
              },
              child: const Text('DELETE',
                  style: TextStyle(
                      color: _kRed, fontWeight: FontWeight.w800)),
            ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _kRed,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              setState(() {
                if (isEdit) {
                  widget.exercises[editIndex] =
                      ExerciseItem(name: name, sets: setsCtrl.text.trim());
                } else {
                  widget.exercises
                      .add(ExerciseItem(name: name, sets: setsCtrl.text.trim()));
                }
              });
              widget.onChanged();
              Navigator.pop(ctx);
            },
            child: Text(
              isEdit ? 'SAVE' : 'ADD',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF12131A),
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // ── Drag handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF35363F),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // ── Sheet header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1F27),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.fitness_center,
                        color: _kRed, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.workoutName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.exercises.length} EXERCISES',
                    style: const TextStyle(
                        color: _kGrey,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 16),
              height: 1,
              color: const Color(0xFF1E1E2A),
            ),
            // ── Exercise list
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                itemCount: widget.exercises.length + 1,
                itemBuilder: (ctx, i) {
                  // Last item = ADD button
                  if (i == widget.exercises.length) {
                    return Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: OutlinedButton.icon(
                        onPressed: () => _showExerciseDialog(),
                        icon: const Icon(Icons.add, color: _kRed),
                        label: const Text(
                          'ADD EXERCISE',
                          style: TextStyle(
                              color: _kRed,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _kRed, width: 1.3),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    );
                  }

                  final ex = widget.exercises[i];
                  return Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1B22),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: const Color(0xFF25262E)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E0F15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                                color: _kRed,
                                fontWeight: FontWeight.w900,
                                fontSize: 14),
                          ),
                        ),
                      ),
                      title: Text(
                        ex.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14),
                      ),
                      subtitle: Text(
                        ex.sets,
                        style: const TextStyle(
                            color: _kGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: Color(0xFF55555F), size: 20),
                        onPressed: () =>
                            _showExerciseDialog(editIndex: i),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Countdown Card ──────────────────────────────────────────────────────────

class _CountdownCard extends StatelessWidget {
  final Duration remaining;
  final VoidCallback onEditGymTime;
  const _CountdownCard({required this.remaining, required this.onEditGymTime});

  String _format(Duration d) {
    final h = d.inHours.remainder(24).toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final timerFontSize = (w * 0.16).clamp(42.0, 72.0);
    final labelFontSize = (w * 0.04).clamp(12.0, 18.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: const Color(0xFF07080D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF101117), width: 1.2),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0, top: 0, bottom: 0,
            child: Opacity(
              opacity: 0.08,
              child: Icon(Icons.timer, size: w * 0.32, color: Colors.white),
            ),
          ),
          Positioned(
            right: 0, top: 0,
            child: IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFF8B8B96), size: 20),
              onPressed: onEditGymTime,
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
            ),
          ),
          Column(
            children: [
              Text(
                'TIME UNTIL GYM',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF6C6C77),
                  fontSize: labelFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _format(remaining),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _kRed,
                  fontSize: timerFontSize,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  shadows: const [
                    Shadow(color: Color(0x66FF2B2B), blurRadius: 22),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TimeLabel('HRS', labelFontSize),
                  SizedBox(width: w * 0.06),
                  _TimeLabel('MIN', labelFontSize),
                  SizedBox(width: w * 0.06),
                  _TimeLabel('SEC', labelFontSize),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  final String text;
  final double fontSize;
  const _TimeLabel(this.text, this.fontSize);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: const Color(0xFFA2A2AB),
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 2,
    ),
  );
}

// ─── Protocol Header ─────────────────────────────────────────────────────────

class _ProtocolHeader extends StatelessWidget {
  final String dayName;
  final WorkoutDay workout;
  const _ProtocolHeader({required this.dayName, required this.workout});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            const Text(
              "TODAY'S PROTOCOL",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                dayName,
                style: const TextStyle(
                  color: _kRed,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          workout.detail,
          style: const TextStyle(
            color: Color(0xFF5A5A64),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ─── Workout Card ─────────────────────────────────────────────────────────────

class _WorkoutCard extends StatelessWidget {
  final WorkoutDay workout;
  final VoidCallback onTap;
  const _WorkoutCard({required this.workout, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _kBorder, width: 1.3),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1B22),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Icon(Icons.fitness_center,
                    color: _kRed, size: 32),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.name,
                    style: const TextStyle(
                      color: Color(0xFFEFEFF2),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    workout.detail,
                    style: const TextStyle(
                      color: _kGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  if (workout.tag.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A1B1B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        workout.tag,
                        style: const TextStyle(
                          color: Color(0xFFFF4A4A),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _kRed, size: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, height: 1),
  );
}

// ─── Upcoming Row ─────────────────────────────────────────────────────────────

class _UpcomingRow extends StatelessWidget {
  final int day1Index;
  final int day2Index;
  final List<WorkoutDay> schedule;
  final Function(int) onEdit;

  const _UpcomingRow({
    required this.day1Index,
    required this.day2Index,
    required this.schedule,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SmallScheduleCard(
            dayIndex: day1Index,
            workout: schedule[day1Index],
            underline: true,
            onEdit: onEdit,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _SmallScheduleCard(
            dayIndex: day2Index,
            workout: schedule[day2Index],
            underline: false,
            onEdit: onEdit,
          ),
        ),
      ],
    );
  }
}

class _SmallScheduleCard extends StatelessWidget {
  final int dayIndex;
  final WorkoutDay workout;
  final bool underline;
  final Function(int) onEdit;

  const _SmallScheduleCard({
    required this.dayIndex,
    required this.workout,
    required this.underline,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _kDayNames[dayIndex],
                style: const TextStyle(
                  color: Color(0xFF73737D),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => onEdit(dayIndex),
                child: const Icon(Icons.edit_outlined,
                    color: Color(0xFF50505B), size: 16),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            workout.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFF2F2F4),
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              height: 1.3,
            ),
          ),
          if (underline) ...[
            const SizedBox(height: 12),
            Container(width: 44, height: 5, color: const Color(0xFFD62929)),
          ] else
            const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─── Next Big Card (3rd upcoming day) ────────────────────────────────────────

class _NextBigCard extends StatelessWidget {
  final int dayIndex;
  final WorkoutDay workout;
  final Function(int) onEdit;

  const _NextBigCard({
    required this.dayIndex,
    required this.workout,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: const BoxDecoration(
        color: _kCard,
        border: Border(
            top: BorderSide(color: Color(0xFFB11D1D), width: 1.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _kDayNames[dayIndex],
                      style: const TextStyle(
                        color: Color(0xFF73737D),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    if (workout.tag.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A1B1B),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          workout.tag,
                          style: const TextStyle(
                            color: Color(0xFFFF4A4A),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  workout.name,
                  style: const TextStyle(
                    color: Color(0xFFF2F2F4),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  workout.detail,
                  style: const TextStyle(
                    color: Color(0xFF555560),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => onEdit(dayIndex),
            child: const _CircleIcon(icon: Icons.edit_outlined, size: 16),
          ),
          const SizedBox(width: 8),
          const _CircleIcon(icon: Icons.timer, size: 16),
        ],
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  const _CircleIcon({required this.icon, required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: const Color(0xFF24252D),
      borderRadius: BorderRadius.circular(19),
    ),
    child: Icon(icon, color: const Color(0xFF8A8A95), size: size),
  );
}

// ─── Streak Card ──────────────────────────────────────────────────────────────

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF252733), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF31333D), width: 1.2),
            ),
            child: const Icon(Icons.person,
                color: Color(0xFF9B9BA5), size: 36),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CURRENT STREAK',
                  style: TextStyle(
                    color: Color(0xFF9A9AA4),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: StreakManager.streakNotifier,
                  builder: (context, streak, child) {
                    return RichText(
                      text: TextSpan(children: [
                        TextSpan(
                          text: '$streak ',
                          style: const TextStyle(
                            color: _kRed,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const TextSpan(
                          text: 'DAYS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ]),
                    );
                  },
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                'RANK',
                style: TextStyle(
                  color: Color(0xFF9A9AA4),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'ELITE III',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Step Count Card ──────────────────────────────────────────────────────────

class _StepCountCard extends StatelessWidget {
  final int currentSteps;
  final int stepGoal;
  final VoidCallback onEditGoal;

  const _StepCountCard({
    required this.currentSteps,
    required this.stepGoal,
    required this.onEditGoal,
  });

  @override
  Widget build(BuildContext context) {
    final progress =
        stepGoal > 0 ? (currentSteps / stepGoal).clamp(0.0, 1.0) : 0.0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.directions_walk,
                      color: _kRed, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'STEP COUNT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit,
                    color: Color(0xFF8B8B96), size: 20),
                onPressed: onEditGoal,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currentSteps.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  '/ $stepGoal',
                  style: const TextStyle(
                    color: _kGrey,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              color: _kRed,
              backgroundColor: _kBorder,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}