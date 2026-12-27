import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SuaMetaApp());

class SuaMetaApp extends StatelessWidget {
  const SuaMetaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sua Meta',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF090A0B),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFD8D8D8),
        surface: Color(0xFF151719),
      ),
    ),
    home: const HomeScreen(),
  );
}

enum GoalType { money, item, period, stopwatch }

String typeName(GoalType type) => switch (type) {
  GoalType.money => 'Dinheiro',
  GoalType.item => 'Item',
  GoalType.period => 'Tempo',
  GoalType.stopwatch => 'Cronômetro',
};

IconData typeIcon(GoalType type) => switch (type) {
  GoalType.money => Icons.account_balance_wallet_outlined,
  GoalType.item => Icons.shopping_bag_outlined,
  GoalType.period => Icons.calendar_month_outlined,
  GoalType.stopwatch => Icons.timer_outlined,
};

class Goal {
  Goal({required this.title, required this.type, this.target = 0, this.current = 0, this.note = ''});
  final String title;
  final GoalType type;
  final double target;
  double current;
  final String note;
  double get progress => target <= 0 ? 0 : (current / target).clamp(0, 1);

  Map<String, dynamic> toJson() => {
    'title': title, 'type': type.name, 'target': target,
    'current': current, 'note': note,
  };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    title: json['title'] as String? ?? 'Meta sem nome',
    type: GoalType.values.firstWhere((value) => value.name == json['type'], orElse: () => GoalType.item),
    target: (json['target'] as num?)?.toDouble() ?? 0,
    current: (json['current'] as num?)?.toDouble() ?? 0,
    note: json['note'] as String? ?? '',
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _storageKey = 'sua_meta_goals_v1';
  bool _isLoading = true;

  final List<Goal> goals = [
    Goal(title: 'Meu novo notebook', type: GoalType.money, target: 4500, current: 1250, note: 'Um passo de cada vez.'),
    Goal(title: 'Aprender algo novo', type: GoalType.period, target: 30, current: 12, note: 'Consistência é tudo.'),
    Goal(title: 'Tênis que eu quero', type: GoalType.item, note: 'Está cada vez mais perto.'),
  ];

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved != null) {
        final decoded = jsonDecode(saved) as List<dynamic>;
        final restored = decoded.map((item) => Goal.fromJson(item as Map<String, dynamic>)).toList();
        if (mounted) setState(() { goals..clear()..addAll(restored); });
      }
    } catch (_) {
      // Dados locais inválidos não impedem a abertura do aplicativo.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGoals() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(goals.map((goal) => goal.toJson()).toList()));
  }

  String money(double value) => 'R\$ ' + value.toStringAsFixed(2).replaceAll('.', ',');

  Future<void> addGoal() async {
    final title = TextEditingController();
    final target = TextEditingController();
    final note = TextEditingController();
    GoalType selected = GoalType.money;

    final result = await showModalBottomSheet<Goal>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121416),
      builder: (sheet) => StatefulBuilder(
        builder: (context, refresh) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Criar uma meta', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              DropdownButtonFormField<GoalType>(
                value: selected,
                decoration: const InputDecoration(labelText: 'Tipo de meta'),
                items: GoalType.values.map((t) => DropdownMenuItem(value: t, child: Text(typeName(t)))).toList(),
                onChanged: (v) => refresh(() => selected = v ?? GoalType.money),
              ),
              const SizedBox(height: 12),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Nome da meta')),
              if (selected == GoalType.money || selected == GoalType.period) ...[
                const SizedBox(height: 12),
                TextField(controller: target, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: selected == GoalType.money ? 'Valor desejado (R$)' : 'Duração em dias')),
              ],
              const SizedBox(height: 12),
              TextField(controller: note, maxLength: 90, decoration: const InputDecoration(labelText: 'Recadinho opcional')),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: () {
                  if (title.text.trim().isEmpty) return;
                  Navigator.pop(sheet, Goal(
                    title: title.text.trim(),
                    type: selected,
                    target: double.tryParse(target.text.replaceAll(',', '.')) ?? 0,
                    note: note.text.trim(),
                  ));
                },
                child: const Text('Salvar meta'),
              )),
            ]),
          ),
        ),
      ),
    );
    title.dispose(); target.dispose(); note.dispose();
    if (result != null && mounted) {
      setState(() => goals.insert(0, result));
      await _saveGoals();
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = goals.where((g) => g.target > 0 && g.progress >= 1).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('sua meta', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -1)),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle_outlined))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addGoal,
        backgroundColor: const Color(0xFFD8D8D8),
        foregroundColor: const Color(0xFF111315),
        icon: const Icon(Icons.add),
        label: const Text('Nova meta', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          const Text('Seu próximo passo começa aqui.', style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF292D30), Color(0xFF151719)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SUAS CONQUISTAS', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(goals.length.toString() + ' metas em andamento', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(done.toString() + ' concluídas • continue no seu ritmo', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ])),
              const Icon(Icons.track_changes_rounded, size: 42, color: Color(0xFFBFC4C8)),
            ]),
          ),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Minhas metas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(goals.length.toString() + ' no total', style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ]),
          const SizedBox(height: 14),
          if (goals.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(35), child: Text('Você ainda não criou metas.')))
          else ...goals.map(goalCard),
        ],
      ),
    );
  }

  Widget goalCard(Goal goal) {
    final detail = goal.type == GoalType.money
      ? money(goal.current) + ' de ' + money(goal.target)
      : goal.type == GoalType.period
        ? goal.current.toStringAsFixed(0) + ' de ' + goal.target.toStringAsFixed(0) + ' dias'
        : typeName(goal.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151719),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFF303438)),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(typeIcon(goal.type), size: 15, color: Colors.white54),
            const SizedBox(width: 6),
            Text(typeName(goal.type).toUpperCase(), style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.1)),
          ]),
          const SizedBox(height: 9),
          Text(goal.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 7),
          Text(detail, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          if (goal.target > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: goal.progress, minHeight: 5, backgroundColor: Colors.white12, valueColor: const AlwaysStoppedAnimation(Color(0xFFD0D3D5)))),
            const SizedBox(height: 5),
            Text((goal.progress * 100).round().toString() + '% concluído', style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ],
          if (goal.note.isNotEmpty) ...[
            const SizedBox(height: 9),
            Text('“' + goal.note + '”', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB9BEC2), fontSize: 11, fontStyle: FontStyle.italic)),
          ],
          if (goal.type == GoalType.money) ...[
            const SizedBox(height: 9),
            Wrap(spacing: 7, children: [
              smallAction('− R$ 10', () async {
                setState(() => goal.current = (goal.current - 10).clamp(0, goal.target).toDouble());
                await _saveGoals();
              }),
              smallAction('+ R$ 10', () async {
                setState(() => goal.current = (goal.current + 10).clamp(0, goal.target).toDouble());
                await _saveGoals();
              }),
            ]),
          ],
        ])),
        const SizedBox(width: 13),
        Container(
          width: 88, height: 104,
          decoration: BoxDecoration(color: const Color(0xFF25292C), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
          child: Icon(typeIcon(goal.type), size: 31, color: Colors.white30),
        ),
      ]),
    );
  }

  Widget smallAction(String label, VoidCallback action) => OutlinedButton(
    onPressed: action,
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: const BorderSide(color: Color(0xFF44494D)),
      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    child: Text(label),
  );
}
