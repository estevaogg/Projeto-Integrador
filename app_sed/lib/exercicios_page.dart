import 'dart:async';
import 'package:flutter/material.dart';

class ExerciciosPage extends StatefulWidget {
  final Function(int segundosTreinados, int xpGanha) onTreinoConcluido;

  const ExerciciosPage({super.key, required this.onTreinoConcluido});

  @override
  State<ExerciciosPage> createState() => _ExerciciosPageState();
}

class _ExerciciosPageState extends State<ExerciciosPage> {
  final List<Map<String, dynamic>> _gruposMusculares = [
    {
      'titulo': 'Geral / Corpo Todo',
      'descricao': 'Treino completo de resistência e condicionamento',
      'icone': Icons.fitness_center,
      'exercicios': [
        {'nome': 'Polichinelos', 'tempoSegundos': 60, 'reps': '30 reps', 'pr': null},
        {'nome': 'Burpees', 'tempoSegundos': 45, 'reps': '15 reps', 'pr': null},
      ],
    },
    {
      'titulo': 'Peito',
      'descricao': 'Exercícios focados em peitoral superior, médio e inferior',
      'icone': Icons.accessibility_new,
      'exercicios': [
        {'nome': 'Flexões Tradicionais', 'tempoSegundos': 45, 'reps': '15 reps', 'pr': null},
        {'nome': 'Flexão Inclinada', 'tempoSegundos': 30, 'reps': '12 reps', 'pr': null},
      ],
    },
    {
      'titulo': 'Costas',
      'descricao': 'Fortalecimento da dorsal e lombar',
      'icone': Icons.align_horizontal_center,
      'exercicios': [
        {'nome': 'Superhomem', 'tempoSegundos': 30, 'reps': '15 reps', 'pr': null},
        {'nome': 'Remada Curvada com Carga', 'tempoSegundos': 60, 'reps': '12 reps', 'pr': null},
      ],
    },
    {
      'titulo': 'Pernas',
      'descricao': 'Quadríceps, posteriores e panturrilhas',
      'icone': Icons.directions_run,
      'exercicios': [
        {'nome': 'Agachamentos', 'tempoSegundos': 60, 'reps': '20 reps', 'pr': null},
        {'nome': 'Afundo Alternado', 'tempoSegundos': 45, 'reps': '16 reps', 'pr': null},
      ],
    },
    {
      'titulo': 'Braços',
      'descricao': 'Bíceps, tríceps e antebraços',
      'icone': Icons.sports_gymnastics,
      'exercicios': [
        {'nome': 'Tríceps Banco', 'tempoSegundos': 45, 'reps': '15 reps', 'pr': null},
        {'nome': 'Rosca Direta', 'tempoSegundos': 45, 'reps': '12 reps', 'pr': null},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Exercícios',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _gruposMusculares.length,
        itemBuilder: (context, index) {
          final grupo = _gruposMusculares[index];
          return Card(
            elevation: 0,
            color: Colors.grey[100],
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFFFC107),
                child: Icon(grupo['icone'], color: Colors.black, size: 28),
              ),
              title: Text(
                grupo['titulo'],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(grupo['descricao']),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ListaExerciciosGrupoPage(
                      tituloGrupo: grupo['titulo'],
                      exercicios: grupo['exercicios'],
                      onTreinoConcluido: widget.onTreinoConcluido,
                    ),
                  ),
                ).then((_) {
                  setState(() {}); // Atualiza tela ao retornar
                });
              },
            ),
          );
        },
      ),
    );
  }
}

// ====================================================================
// LISTA DE EXERCÍCIOS DE UM GRUPO MUSCULAR
// ====================================================================

class ListaExerciciosGrupoPage extends StatefulWidget {
  final String tituloGrupo;
  final List<Map<String, dynamic>> exercicios;
  final Function(int segundosTreinados, int xpGanha) onTreinoConcluido;

  const ListaExerciciosGrupoPage({
    super.key,
    required this.tituloGrupo,
    required this.exercicios,
    required this.onTreinoConcluido,
  });

  @override
  State<ListaExerciciosGrupoPage> createState() => _ListaExerciciosGrupoPageState();
}

class _ListaExerciciosGrupoPageState extends State<ListaExerciciosGrupoPage> {
  void _iniciarExercicio(Map<String, dynamic> exercicio) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ExecucaoExercicioDialog(
        exercicio: exercicio,
        onFinalizado: (tempoGasto, repsFeitas) {
          setState(() {
            exercicio['pr'] = '$repsFeitas reps (PR)';
          });
          const xpGanha = 50; // XP por exercício finalizado
          widget.onTreinoConcluido(tempoGasto, xpGanha);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.tituloGrupo,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.exercicios.length,
        itemBuilder: (context, index) {
          final ex = widget.exercicios[index];
          return Card(
            elevation: 0,
            color: Colors.grey[100],
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex['nome'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sugerido: ${ex['reps']} | ${ex['tempoSegundos']} seg',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        if (ex['pr'] != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'PR: ${ex['pr']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _iniciarExercicio(ex),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Iniciar'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ====================================================================
// DIÁLOGO DE TIMER E INFORMAÇÃO DE REPETIÇÕES (PR)
// ====================================================================

class ExecucaoExercicioDialog extends StatefulWidget {
  final Map<String, dynamic> exercicio;
  final Function(int tempoGasto, int repsFeitas) onFinalizado;

  const ExecucaoExercicioDialog({
    super.key,
    required this.exercicio,
    required this.onFinalizado,
  });

  @override
  State<ExecucaoExercicioDialog> createState() => _ExecucaoExercicioDialogState();
}

class _ExecucaoExercicioDialogState extends State<ExecucaoExercicioDialog> {
  late int _segundosRestantes;
  late int _tempoTotal;
  Timer? _timer;
  bool _concluido = false;
  final TextEditingController _repsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tempoTotal = widget.exercicio['tempoSegundos'];
    _segundosRestantes = _tempoTotal;
    _iniciarTimer();
  }

  void _iniciarTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_segundosRestantes > 0) {
        setState(() => _segundosRestantes--);
      } else {
        _timer?.cancel();
        setState(() => _concluido = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.exercicio['nome'],
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_concluido) ...[
              const SizedBox(height: 16),
              Text(
                '$_segundosRestantes',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFC107),
                ),
              ),
              const Text('segundos restantes'),
            ] else ...[
              const Icon(Icons.check_circle, color: Colors.green, size: 60),
              const SizedBox(height: 12),
              const Text(
                'Tempo Esgotado!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _repsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantas repetições fez?',
                  hintText: 'Ex: 15',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_concluido)
          ElevatedButton(
            onPressed: () {
              final reps = int.tryParse(_repsController.text) ?? 0;
              widget.onFinalizado(_tempoTotal, reps);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
              foregroundColor: Colors.black,
            ),
            child: const Text('Salvar PR (+50 XP)'),
          )
      ],
    );
  }
}