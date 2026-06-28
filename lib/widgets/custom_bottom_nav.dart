import 'package:flutter/material.dart';
import '../views/train.dart';
import '../views/explore.dart';
import '../views/diet.dart';
import '../views/profile.dart';

class TreinixBottomNav extends StatelessWidget {
  final int currentIndex;

  const TreinixBottomNav({
    super.key,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget nextScreen;
    switch (index) {
      case 0:
        nextScreen = const TrainScreen();
        break;
      case 1:
        nextScreen = const ExploreScreen();
        break;
      case 2:
        nextScreen = const DietScreen();
        break;
      case 3:
        nextScreen = const ProfileScreen();
        break;
      default:
        nextScreen = const TrainScreen();
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => nextScreen,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Color(0xFF1E1E24),
            width: 1.2,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.fitness_center,
            label: "TRAIN",
            active: currentIndex == 0,
            onTap: () => _onItemTapped(context, 0),
          ),
          _NavItem(
            icon: Icons.explore,
            label: "EXPLORE",
            active: currentIndex == 1,
            onTap: () => _onItemTapped(context, 1),
          ),
          _NavItem(
            icon: Icons.restaurant,
            label: "DIET",
            active: currentIndex == 2,
            onTap: () => _onItemTapped(context, 2),
          ),
          _NavItem(
            icon: Icons.person,
            label: "PROFILE",
            active: currentIndex == 3,
            onTap: () => _onItemTapped(context, 3),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color =
        active ? const Color(0xFFFF2B2B) : const Color(0xFF7D7D87);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
