import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/skill.dart';
import 'progress_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _skillController = TextEditingController();
  final List<Skill> _skills = [];
  static const String _skillsKey = 'user_skills';
  int? _selectedSkillIndex;

  @override
  void initState() {
    super.initState();
    _loadSkills();
  }

  Future<void> _loadSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final skillsJson = prefs.getStringList(_skillsKey) ?? [];
    setState(() {
      _skills.clear();
      for (final skillJson in skillsJson) {
        try {
          // Try to parse as JSON first
          if (skillJson.startsWith('{') && skillJson.endsWith('}')) {
            final Map<String, dynamic> skillMap = Map<String, dynamic>.from(
              skillJson.split(',').asMap().map((key, value) {
                final parts = value.split(':');
                if (parts.length >= 2) {
                  final cleanKey = parts[0].trim().replaceAll('{', '').replaceAll('"', '');
                  final cleanValue = parts[1].trim().replaceAll('}', '').replaceAll('"', '');
                  return MapEntry(cleanKey, cleanValue);
                }
                return MapEntry('', '');
              })
            );
            _skills.add(Skill.fromJson(skillMap));
          } else {
            // Handle legacy format (simple string skills)
            _skills.add(Skill(name: skillJson));
          }
        } catch (e) {
          // Fallback: treat as simple skill name
          final cleanName = skillJson.replaceAll('{', '').replaceAll('}', '').replaceAll('"', '').replaceAll(':', '').replaceAll(',', '').replaceAll("'", '').trim();
          if (cleanName.isNotEmpty) {
            _skills.add(Skill(name: cleanName));
          }
        }
      }
    });
  }

  Future<void> _saveSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final skillsJson = _skills.map((skill) => 
      'name:${skill.name},progress:${skill.progress.toString()},tasks:${skill.tasks.map((t) => '${t.id}:${t.title}:${t.isCompleted}').join(';')}'
    ).toList();
    await prefs.setStringList(_skillsKey, skillsJson);
  }

  void _addSkill() {
    if (_skillController.text.trim().isNotEmpty) {
      setState(() {
        _skills.add(Skill(name: _skillController.text.trim()));
        _skillController.clear();
      });
      _saveSkills();
    }
  }

  void _deleteSkill(int index) {
    setState(() {
      _skills.removeAt(index);
      if (_selectedSkillIndex == index) {
        _selectedSkillIndex = null;
      } else if (_selectedSkillIndex != null && _selectedSkillIndex! > index) {
        _selectedSkillIndex = _selectedSkillIndex! - 1;
      }
    });
    _saveSkills();
  }

  void _navigateToProgressPage(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProgressPage(
          skill: _skills[index],
          onUpdate: (updatedSkill) {
            setState(() {
              _skills[index] = updatedSkill;
            });
            _saveSkills();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Center(
          child: const Text(
            'Hey Shams',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Glass header
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add New Skill',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _skillController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Enter a new skill...',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        child: IconButton(
                          onPressed: _addSkill,
                          icon: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Skills list
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: _skills.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 64,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Start adding your skills above',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _skills.length,
                              itemBuilder: (context, index) {
                                final skill = _skills[index];
                                final progress = skill.calculateProgress();
                                final isCompleted = progress >= 100.0;
                                final isSelected = _selectedSkillIndex == index;
                                
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isCompleted 
                                        ? Colors.green.withOpacity(0.2)
                                        : isSelected 
                                            ? Colors.white.withOpacity(0.1)
                                            : Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected 
                                          ? Colors.white.withOpacity(0.3)
                                          : isCompleted
                                              ? Colors.green.withOpacity(0.5)
                                              : Colors.white.withOpacity(0.1),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      _navigateToProgressPage(index);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                skill.name,
                                                style: TextStyle(
                                                  color: isCompleted ? Colors.green.shade300 : Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                            if (isCompleted)
                                              Icon(
                                                Icons.check_circle,
                                                color: Colors.green.shade300,
                                                size: 20,
                                              ),
                                            IconButton(
                                              onPressed: () => _deleteSkill(index),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.white70,
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  'Progress',
                                                  style: TextStyle(
                                                    color: Colors.white.withOpacity(0.7),
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                Text(
                                                  '${progress.toInt()}%',
                                                  style: TextStyle(
                                                    color: isCompleted ? Colors.green.shade300 : Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            AnimatedContainer(
                                              duration: const Duration(milliseconds: 300),
                                              height: 6,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(3),
                                              ),
                                              child: FractionallySizedBox(
                                                alignment: Alignment.centerLeft,
                                                widthFactor: progress / 100.0,
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 300),
                                                  decoration: BoxDecoration(
                                                    color: isCompleted ? Colors.green : Colors.blue,
                                                    borderRadius: BorderRadius.circular(3),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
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
