import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/streak_manager.dart';

class TreinixHeader extends StatelessWidget {
  const TreinixHeader({super.key});

  void _showNotePad(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final String initialNote = prefs.getString('user_note') ?? "";
    final TextEditingController controller = TextEditingController(text: initialNote);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF17181D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFF1E1E24))),
        title: Row(
          children: const [
            Icon(Icons.edit_note, color: Color(0xFFFF2B2B), size: 30),
            SizedBox(width: 12),
            Text(
              "TRAINING NOTES",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1),
            ),
          ],
        ),
        content: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxHeight: 300),
          child: TextField(
            controller: controller,
            maxLines: null,
            expands: true,
            style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
            decoration: const InputDecoration(
              hintText: "Log your sets, reps, or thoughts...",
              hintStyle: TextStyle(color: Color(0xFF30313A)),
              border: InputBorder.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("DISCARD", style: TextStyle(color: Color(0xFF85858F), fontWeight: FontWeight.w800)),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFF2B2B),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              onPressed: () async {
                await prefs.setString('user_note', controller.text);
                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("NOTES UPDATED"),
                      backgroundColor: Color(0xFFFF2B2B),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text("SAVE NOTES", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 18, 16),
      child: Row(
        children: [
          const Text(
            "TREINIX",
            style: TextStyle(
              color: Color(0xFFFF2B2B),
              fontSize: 40,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              height: 1,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _showNotePad(context),
            icon: const Icon(
              Icons.note_add_outlined,
              color: Color(0xFF85858F),
              size: 30,
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: StreakManager.streakNotifier,
            builder: (context, streak, child) {
              return IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("STREAK: $streak DAYS 🔥"),
                      duration: const Duration(seconds: 1),
                      backgroundColor: const Color(0xFFFF2B2B),
                    ),
                  );
                },
                icon: const Text(
                  "🔥",
                  style: TextStyle(fontSize: 26),
                ),
              );
            },
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("No new notifications"),
                  duration: Duration(seconds: 1),
                  backgroundColor: Color(0xFF1E1E24),
                ),
              );
            },
            icon: const Icon(
              Icons.notifications,
              color: Color(0xFF85858F),
              size: 34,
            ),
          ),
        ],
      ),
    );
  }
}
