import 'package:flutter/material.dart';
import '../logic/role_distributor.dart';
import 'reveal_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final List<String> _names = [];

  void _addPlayer() {
    final text = _nameController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _names.add(text);
      _nameController.clear();
    });
  }

  void _startGame() {
    if (_names.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف 5 لاعبين على الأقل لبدء اللعبة')),
      );
      return;
    }

    final players = RoleDistributor.assignRoles(_names);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RevealScreen(players: players)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int mafiaPreview = _names.length > 6 ? 2 : 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة اللاعبين'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    onSubmitted: (_) => _addPlayer(),
                    decoration: InputDecoration(
                      hintText: 'اكتب اسم اللاعب...',
                      filled: true,
                      fillColor: const Color(0xFF232946),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _addPlayer,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFEEC170),
                    foregroundColor: const Color(0xFF121629),
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF232946),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('عدد اللاعبين: ${_names.length}'),
                  Text(
                    'المافيا: ${_names.isEmpty ? "-" : mafiaPreview}',
                    style: const TextStyle(color: Color(0xFFEEC170)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _names.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: const Color(0xFF232946),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF121629),
                        child: Text('${index + 1}'),
                      ),
                      title: Text(_names[index]),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _names.removeAt(index)),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEEC170),
                  foregroundColor: const Color(0xFF121629),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text(
                  'توزيع الأدوار والبدء',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
