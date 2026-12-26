import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/section_heading.dart';

class CareerGrowthScreen extends StatelessWidget {
  const CareerGrowthScreen({super.key, this.onExplore});
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      const Text('Career Growth', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -.7)),
      const SizedBox(height: 6),
      Text('Build the skills for your next career move.', style: TextStyle(color: Colors.grey.shade700)),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppTheme.deepBrand, borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('YOUR CAREER GOAL', style: TextStyle(color: Color(0xFFD8CFFF), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
        SizedBox(height: 8), Text('Senior AI Product Engineer', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
        SizedBox(height: 8), Text('2 of 5 courses completed', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 28),
      const SectionHeading('Skill Gap Analysis'), const SizedBox(height: 12),
      const _SkillRow(label: 'Product strategy', progress: .72, color: Colors.green),
      const _SkillRow(label: 'Cloud architecture', progress: .42, color: AppTheme.brand),
      const _SkillRow(label: 'Applied AI engineering', progress: .28, color: Colors.orange),
      const SizedBox(height: 24), const SectionHeading('Recommended Skills to Close Gaps'), const SizedBox(height: 12),
      const Wrap(spacing: 8, runSpacing: 8, children: [Chip(label: Text('Cloud Architecture')), Chip(label: Text('MLOps')), Chip(label: Text('Product Discovery'))]),
      const SizedBox(height: 24), SectionHeading('Learning Roadmap', action: 'Explore', onTap: onExplore), const SizedBox(height: 12),
      const _RoadmapCard(title: 'Cloud Architecture with AWS', detail: 'Recommended next • 12h 40m'),
      const _RoadmapCard(title: 'Applied Python & AI Engineering', detail: 'In progress • 8h 30m'),
    ],
  );
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.label, required this.progress, required this.color});
  final String label; final double progress; final Color color;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), Text('${(progress * 100).round()}%', style: TextStyle(color: color, fontWeight: FontWeight.w800))]),
    const SizedBox(height: 7), LinearProgressIndicator(value: progress, minHeight: 8, borderRadius: BorderRadius.circular(8), color: color),
  ]));
}

class _RoadmapCard extends StatelessWidget {
  const _RoadmapCard({required this.title, required this.detail});
  final String title; final String detail;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: const CircleAvatar(backgroundColor: Color(0xFFECE8FF), child: Icon(Icons.school_rounded, color: AppTheme.brand)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(detail), trailing: const Icon(Icons.chevron_right_rounded)));
}
