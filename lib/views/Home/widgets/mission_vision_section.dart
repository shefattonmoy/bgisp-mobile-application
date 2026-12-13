// lib/views/Home/widgets/mission_vision_section.dart
import 'package:material_ui/material_ui.dart';

class MissionVisionSection extends StatelessWidget {
  final Map<String, String> t;

  const MissionVisionSection({super.key, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.blue.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 992) {
            return Column(
              children: [
                _buildMissionCard(),
                const SizedBox(height: 20),
                _buildVisionCard(),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildMissionCard()),
              const SizedBox(width: 20),
              Expanded(child: _buildVisionCard()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMissionCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF70d3d3)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF008080).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.visibility, color: Colors.white, size: 35),
          ),
          const SizedBox(height: 20),
          Text(
            t['mission'] ?? 'Our Mission',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2c3e50),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 50,
            height: 3,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF70d3d3)],
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t['missionText'] ?? '',
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF495057),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisionCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF70d3d3)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF008080).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.public, color: Colors.white, size: 35),
          ),
          const SizedBox(height: 20),
          Text(
            t['vision'] ?? 'Our Vision',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2c3e50),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 50,
            height: 3,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF70d3d3)],
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t['visionText'] ?? '',
            textAlign: TextAlign.justify,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF495057),
            ),
          ),
        ],
      ),
    );
  }
}
