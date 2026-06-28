import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../authentication/login.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/treinix_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  String userName = "MARCUS VANCE";
  String heightVal = "185 CM";
  String weightVal = "142 KG";
  String goalVal = "220 KG";

  String workoutReminderTime = "06:00 AM";
  bool isWorkoutReminderEnabled = true;
  bool isSyncHealthDataEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        userName = prefs.getString('userName') ?? "MARCUS VANCE";
        heightVal = prefs.getString('heightVal') ?? "185 CM";
        weightVal = prefs.getString('weightVal') ?? "142 KG";
        goalVal = prefs.getString('goalVal') ?? "220 KG";
        workoutReminderTime = prefs.getString('workoutReminderTime') ?? "06:00 AM";
        isWorkoutReminderEnabled = prefs.getBool('isWorkoutReminderEnabled') ?? true;
        isSyncHealthDataEnabled = prefs.getBool('isSyncHealthDataEnabled') ?? true;

        String? imagePath = prefs.getString('profileImagePath');
        if (imagePath != null) {
          _imageFile = XFile(imagePath);
        }
      });
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }

  Future<void> _saveData(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      }
    } catch (e) {
      debugPrint("Error saving $key: $e");
    }
  }

  void _editName() {
    final TextEditingController controller = TextEditingController(text: userName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF17181D),
        title: const Text(
          "EDIT NAME",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: "FULL NAME",
            labelStyle: TextStyle(color: Color(0xFF85858F)),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1E1E24))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF2B2B))),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Color(0xFF85858F))),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() => userName = controller.text.toUpperCase());
                _saveData('userName', userName);
              }
              Navigator.pop(context);
            },
            child: const Text("SAVE", style: TextStyle(color: Color(0xFFFF2B2B))),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
        _saveData('profileImagePath', pickedFile.path);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _editStat(String title, String key, String currentValue, String unit, Function(String) onSave) {
    final TextEditingController controller = TextEditingController(text: currentValue.split(' ')[0]);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF17181D),
        title: Text(
          "EDIT $title",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: "$title ($unit)",
            labelStyle: const TextStyle(color: Color(0xFF85858F)),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1E1E24))),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF2B2B))),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Color(0xFF85858F))),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                String newValue = "${controller.text} $unit";
                onSave(newValue);
                _saveData(key, newValue);
              }
              Navigator.pop(context);
            },
            child: const Text("SAVE", style: TextStyle(color: Color(0xFFFF2B2B))),
          ),
        ],
      ),
    );
  }

  Future<void> _editTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFF2B2B),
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
      final String formattedTime = picked.format(context);
      setState(() {
        workoutReminderTime = "Daily $formattedTime";
      });
      _saveData('workoutReminderTime', workoutReminderTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: const TreinixBottomNav(currentIndex: 3),
      body: SafeArea(
        child: Column(
          children: [
            const TreinixHeader(),
            Container(height: 1, color: const Color(0xFF1E1E24)),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _profileCard(context),
                    const SizedBox(height: 34),
                    _personalBests(context),
                    const SizedBox(height: 34),
                    _preferences(context),
                    const SizedBox(height: 34),
                    _logoutButton(context),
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

  // PROFILE CARD
  Widget _profileCard(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: (w * 0.35).clamp(120.0, 160.0),
                height: (w * 0.4).clamp(130.0, 180.0),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFF2B2B), width: 2),
                  borderRadius: BorderRadius.circular(16),
                  color: const Color(0xFF17181D),
                  image: _imageFile != null
                      ? DecorationImage(
                          image: kIsWeb
                              ? NetworkImage(_imageFile!.path)
                              : FileImage(File(_imageFile!.path)) as ImageProvider,
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _imageFile == null
                    ? const Center(
                        child: Icon(Icons.person, color: Color(0xFF30313A), size: 80),
                      )
                    : null,
              ),
            ),
            Positioned(
              bottom: -12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF2B2B),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "PRO MEMBER",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ),
            )
          ],
        ),
        const SizedBox(height: 28),
        GestureDetector(
          onTap: _editName,
          child: Text(
            userName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "ELITE TIER • SINCE 2022",
          style: TextStyle(
            color: Color(0xFF85858F),
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  // PERSONAL BESTS
  Widget _personalBests(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              "BODY METRICS",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16),
            ),
            Text(
              "HISTORY",
              style: TextStyle(color: Color(0xFFFF2B2B), fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _editStat("HEIGHT", "heightVal", heightVal, "CM", (val) => setState(() => heightVal = val)),
                child: _pbCard("HEIGHT", heightVal, context),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: GestureDetector(
                onTap: () => _editStat("WEIGHT", "weightVal", weightVal, "KG", (val) => setState(() => weightVal = val)),
                child: _pbCard("WEIGHT", weightVal, context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => _editStat("GOAL", "goalVal", goalVal, "KG", (val) => setState(() => goalVal = val)),
          child: _pbCard("GOAL", goalVal, context, large: true),
        ),
      ],
    );
  }

  Widget _pbCard(String title, String value, BuildContext context, {bool large = false}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF07080D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Color(0xFF85858F), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          if (large) const Icon(Icons.bar_chart, color: Color(0xFFFF2B2B), size: 28),
        ],
      ),
    );
  }

  // PREFERENCES
  Widget _preferences(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "PREFERENCES",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16),
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 18),
        _toggleTile(
          Icons.access_time,
          "Workout Reminders",
          workoutReminderTime,
          isWorkoutReminderEnabled,
          onToggle: (val) {
            setState(() => isWorkoutReminderEnabled = val);
            _saveData('isWorkoutReminderEnabled', val);
          },
          onTap: _editTime,
        ),
        const SizedBox(height: 12),
        _toggleTile(
          Icons.sync,
          "Sync Health Data",
          "Apple Health & Strava",
          isSyncHealthDataEnabled,
          onToggle: (val) {
            setState(() => isSyncHealthDataEnabled = val);
            _saveData('isSyncHealthDataEnabled', val);
          },
        ),
        const SizedBox(height: 12),
        _navTile(Icons.security, "Security & Privacy", "Password and biometrics"),
      ],
    );
  }

  Widget _toggleTile(IconData icon, String title, String subtitle, bool value, {required Function(bool) onToggle, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF07080D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1E1E24)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF85858F), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF85858F), fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onToggle,
              activeColor: const Color(0xFFFF2B2B),
              activeTrackColor: const Color(0x33FF2B2B),
            )
          ],
        ),
      ),
    );
  }

  Widget _navTile(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF07080D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E24)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF85858F), size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Color(0xFF85858F), fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF30313A))
        ],
      ),
    );
  }

  // LOGOUT
  Widget _logoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF30313A)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', false);
          await prefs.remove('sessionToken');
          
          if (!context.mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        },
        child: const Text(
          "LOGOUT SESSION",
          style: TextStyle(color: Color(0xFF85858F), fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.5),
        ),
      ),
    );
  }
}