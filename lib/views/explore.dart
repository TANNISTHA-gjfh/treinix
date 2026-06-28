import 'package:flutter/material.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/treinix_header.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: const TreinixBottomNav(currentIndex: 1),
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
                    const Text(
                      "EXPLORE\nTHE FIELD",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "DISCOVER NEW PROTOCOLS & ATHLETES",
                      style: TextStyle(
                        color: Color(0xFF85858F),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _CategoryScroll(),
                    const SizedBox(height: 28),
                    const _SectionTitle(title: "FEATURED PROGRAMS"),
                    const SizedBox(height: 16),
                    const _ProgramCard(
                      title: "TITAN STRENGTH",
                      subtitle: "8 WEEKS • ADVANCED",
                      gradientColor: Color(0xFFFF2B2B),
                    ),
                    const SizedBox(height: 14),
                    const _ProgramCard(
                      title: "SHRED SYSTEM",
                      subtitle: "6 WEEKS • INTERMEDIATE",
                      gradientColor: Color(0xFF555566),
                    ),
                    const SizedBox(height: 14),
                    const _ProgramCard(
                      title: "MOBILITY MASTER",
                      subtitle: "4 WEEKS • BEGINNER",
                      gradientColor: Color(0xFF1A6B3A),
                    ),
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

class _CategoryScroll extends StatelessWidget {
  const _CategoryScroll();

  @override
  Widget build(BuildContext context) {
    const categories = ["ALL", "STRENGTH", "HYPERTROPHY", "ENDURANCE", "MOBILITY"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories
            .map((cat) => _CategoryChip(cat, isActive: cat == "ALL"))
            .toList(),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isActive;
  const _CategoryChip(this.label, {this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFF2B2B) : const Color(0xFF17181D),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isActive ? const Color(0xFFFF2B2B) : const Color(0xFF30313A),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFFAAAAAA),
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        height: 1,
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color gradientColor;

  const _ProgramCard({
    required this.title,
    required this.subtitle,
    required this.gradientColor,
  });

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final cardHeight = (h * 0.22).clamp(140.0, 210.0);

    return Container(
      width: double.infinity,
      height: cardHeight,
      decoration: BoxDecoration(
        color: const Color(0xFF121217),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E24)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    gradientColor.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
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