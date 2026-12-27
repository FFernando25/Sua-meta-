import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SuaMetaMark extends StatelessWidget {
  const SuaMetaMark({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF27E7FF), Color(0xFF287BFF), Color(0xFFB52CFF)],
          ).createShader(bounds),
          child: Icon(Icons.track_changes_rounded, size: size * 0.94, color: Colors.white),
        ),
        Positioned(
          right: -size * 0.02,
          top: -size * 0.02,
          child: Icon(Icons.north_east_rounded, size: size * 0.48, color: const Color(0xFF38E8FF)),
        ),
        Positioned(
          right: -size * 0.02,
          bottom: -size * 0.01,
          child: Container(
            width: size * 0.37,
            height: size * 0.37,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF24DFFF), Color(0xFF8B35FF)],
              ),
              border: Border.all(color: const Color(0xFF101216), width: 1.5),
            ),
            child: Icon(Icons.check_rounded, size: size * 0.27, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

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
      scaffoldBackgroundColor: const Color(0xFF08090A),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFD5D9DC),
        secondary: Color(0xFF8D969D),
        surface: Color(0xFF171A1D),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF08090A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(color: Color(0xFFF0F1F2), fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: 2.2),
        iconTheme: IconThemeData(color: Color(0xFFD5D9DC)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF202428),
        labelStyle: TextStyle(color: Color(0xFF9BA2A8)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF343A3F))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF343A3F))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFB8C0C6), width: 1.4)),
      ),
      snackBarTheme: const SnackBarThemeData(backgroundColor: Color(0xFF292E32), behavior: SnackBarBehavior.floating),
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
  Goal({required this.title, required this.type, this.target = 0, this.current = 0, this.note = '', this.elapsedSeconds = 0});
  String title;
  final GoalType type;
  double target;
  double current;
  String note;
  int elapsedSeconds;
  double get progress => target <= 0 ? 0 : (current / target).clamp(0, 1);

  Map<String, dynamic> toJson() => {
    'title': title, 'type': type.name, 'target': target,
    'current': current, 'note': note, 'elapsedSeconds': elapsedSeconds,
  };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    title: json['title'] as String? ?? 'Meta sem nome',
    type: GoalType.values.firstWhere((value) => value.name == json['type'], orElse: () => GoalType.item),
    target: (json['target'] as num?)?.toDouble() ?? 0,
    current: (json['current'] as num?)?.toDouble() ?? 0,
    note: json['note'] as String? ?? '',
    elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? 0,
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
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  Goal? _activeStopwatchGoal;

  final List<Goal> goals = [];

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

  String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return [hours, minutes, secs].map((v) => v.toString().padLeft(2, '0')).join(':');
  }

  Future<void> advanceProgress(Goal goal) async {
    if (goal.type == GoalType.item || goal.type == GoalType.period) {
      setState(() => goal.current = (goal.current + 1).clamp(0, goal.target).toDouble());
      await _saveGoals();
    }
  }

  Future<void> toggleStopwatch(Goal goal) async {
    if (_activeStopwatchGoal == goal && _stopwatch.isRunning) {
      _stopwatch.stop();
      goal.elapsedSeconds += _stopwatch.elapsed.inSeconds;
      _stopwatch.reset();
      _ticker?.cancel();
      setState(() {});
      await _saveGoals();
      return;
    }
    if (_stopwatch.isRunning && _activeStopwatchGoal != null) {
      _stopwatch.stop();
      _activeStopwatchGoal!.elapsedSeconds += _stopwatch.elapsed.inSeconds;
      _stopwatch.reset();
      await _saveGoals();
    }
    _activeStopwatchGoal = goal;
    _stopwatch.start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
    setState(() {});
  }

  Future<void> resetStopwatch(Goal goal) async {
    if (_activeStopwatchGoal == goal && _stopwatch.isRunning) _stopwatch.stop();
    if (_activeStopwatchGoal == goal) {
      _stopwatch.reset();
      _ticker?.cancel();
    }
    setState(() => goal.elapsedSeconds = 0);
    await _saveGoals();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> editGoal(Goal goal) async {
    final title = TextEditingController(text: goal.title);
    final target = TextEditingController(text: goal.target == 0 ? '' : goal.target.toString());
    final note = TextEditingController(text: goal.note);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: const Color(0xFF191C1F),
        title: const Text('Editar meta'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, maxLength: 120, decoration: const InputDecoration(labelText: 'Nome')),
          if (goal.type == GoalType.money || goal.type == GoalType.period)
            TextField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: goal.type == GoalType.money ? 'Objetivo em R\$' : 'Duração em dias')),
          TextField(controller: note, maxLength: 500, decoration: const InputDecoration(labelText: 'Recadinho')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            if (title.text.trim().isEmpty) return;
            goal.title = title.text.trim();
            goal.note = note.text.trim();
            if (goal.type == GoalType.money || goal.type == GoalType.period) {
              goal.target = double.tryParse(target.text.replaceAll(',', '.')) ?? goal.target;
            }
            Navigator.pop(dialog, true);
          }, child: const Text('Salvar')),
        ],
      ),
    );
    title.dispose(); target.dispose(); note.dispose();
    if (result == true && mounted) { setState(() {}); await _saveGoals(); }
  }

  Future<void> deleteGoal(Goal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: const Color(0xFF191C1F),
        title: const Text('Excluir esta meta?'),
        content: Text('“${goal.title}” será removida deste dispositivo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => goals.remove(goal));
      await _saveGoals();
    }
  }

  Future<void> changeAmount(Goal goal, {required bool add}) async {
    final amount = TextEditingController();
    final value = await showDialog<double>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: const Color(0xFF191C1F),
        title: Text(add ? 'Adicionar valor' : 'Retirar valor'),
        content: TextField(controller: amount, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(prefixText: 'R\$ ', hintText: '0,00')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            final parsed = double.tryParse(amount.text.trim().replaceAll(',', '.'));
            if (parsed == null || parsed <= 0) return;
            Navigator.pop(dialog, parsed);
          }, child: const Text('Confirmar')),
        ],
      ),
    );
    amount.dispose();
    if (value != null && mounted) {
      setState(() => goal.current = (goal.current + (add ? value : -value)).clamp(0, goal.target > 0 ? goal.target : double.infinity).toDouble());
      await _saveGoals();
    }
  }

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
                TextField(controller: target, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: selected == GoalType.money ? 'Valor desejado (R\$)' : 'Duração em dias')),
              ],
              const SizedBox(height: 12),
              TextField(controller: note, maxLength: 500, decoration: const InputDecoration(labelText: 'Recadinho opcional')),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: () {
                  if (title.text.trim().isEmpty) return;
                  Navigator.pop(sheet, Goal(
                    title: title.text.trim(),
                    type: selected,
                    target: selected == GoalType.item ? 1 : (double.tryParse(target.text.replaceAll(',', '.')) ?? 0),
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
        toolbarHeight: 72,
        title: const Text('SUA META'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: const Color(0xFF1C2023), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFF3B4248))),
              child: const SuaMetaMark(size: 29),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addGoal,
        backgroundColor: const Color(0xFFD5D9DC),
        foregroundColor: const Color(0xFF101214),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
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
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF343A3F), Color(0xFF1B1F22), Color(0xFF111315)], stops: [0, 0.48, 1]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF555E65), width: 0.8),
              boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 22, offset: Offset(0, 10)), BoxShadow(color: Color(0x18FFFFFF), blurRadius: 1, offset: Offset(0, 1))],
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SUAS CONQUISTAS', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(goals.length.toString() + ' metas em andamento', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(done.toString() + ' concluídas • continue no seu ritmo', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ])),
              Container(
                width: 58, height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF626B72), Color(0xFF252A2E)]),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF929BA2), width: 0.7),
                ),
                child: const SuaMetaMark(size: 46),
              ),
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
    final elapsed = goal.elapsedSeconds + (_activeStopwatchGoal == goal && _stopwatch.isRunning ? _stopwatch.elapsed.inSeconds : 0);
    final detail = goal.type == GoalType.stopwatch
      ? formatDuration(elapsed)
      : goal.type == GoalType.money
      ? money(goal.current) + ' de ' + money(goal.target)
      : goal.type == GoalType.period
        ? goal.current.toStringAsFixed(0) + ' de ' + goal.target.toStringAsFixed(0) + ' dias'
        : typeName(goal.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF22272B), Color(0xFF15181B), Color(0xFF111315)]),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFF3B4248), width: 0.8),
        boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 15, offset: Offset(0, 7))],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(typeIcon(goal.type), size: 15, color: Colors.white54),
            const SizedBox(width: 6),
            Text(typeName(goal.type).toUpperCase(), style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.1)),
            const Spacer(),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 19,
              onSelected: (value) {
                if (value == 'edit') editGoal(goal);
                if (value == 'delete') deleteGoal(goal);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(value: 'delete', child: Text('Excluir')),
              ],
            ),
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
            Text('“' + goal.note + '”', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB9BEC2), fontSize: 11, fontStyle: FontStyle.italic)),
          ],
          if (goal.type == GoalType.money) ...[
            const SizedBox(height: 9),
            Wrap(spacing: 7, runSpacing: 7, children: [
              smallAction('− valor', () => changeAmount(goal, add: false)),
              smallAction('+ valor', () => changeAmount(goal, add: true)),
            ]),
          ],
          if (goal.type == GoalType.item || goal.type == GoalType.period) ...[
            const SizedBox(height: 9),
            smallAction(goal.type == GoalType.item ? 'Marcar como concluído' : '+ 1 dia', () => advanceProgress(goal)),
          ],
          if (goal.type == GoalType.stopwatch) ...[
            const SizedBox(height: 9),
            Wrap(spacing: 7, runSpacing: 7, children: [
              smallAction(_activeStopwatchGoal == goal && _stopwatch.isRunning ? 'Pausar' : 'Iniciar', () => toggleStopwatch(goal)),
              smallAction('Zerar', () => resetStopwatch(goal)),
            ]),
          ],
        ])),
        const SizedBox(width: 13),
        Container(
          width: 88, height: 104,
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A4248), Color(0xFF252B30), Color(0xFF1A1E21)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF59636B), width: 0.8),
          ),
          child: Icon(typeIcon(goal.type), size: 34, color: const Color(0xFFB9C1C7)),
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

// Build metadata: launcher logo is configured in the Android build workflow.
