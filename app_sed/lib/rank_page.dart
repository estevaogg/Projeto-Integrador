import 'package:flutter/material.dart';

class RankPage extends StatefulWidget {
  const RankPage({super.key});

  @override
  State<RankPage> createState() => _RankPageState();
}

class _RankPageState extends State<RankPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _categorias = [
    'Geral',
    'Peito',
    'Costas',
    'Pernas',
    'Braços'
  ];

  // Dados de exemplo para o ranking
  final Map<String, List<Map<String, dynamic>>> _rankings = {
    'Geral': [
      {'nome': 'Carlos Silva', 'nivel': 45, 'xp': 12500},
      {'nome': 'Ana Oliveira', 'nivel': 42, 'xp': 11200},
      {'nome': 'João Pedro', 'nivel': 38, 'xp': 9800},
      {'nome': 'Lucas Santos', 'nivel': 35, 'xp': 8900},
      {'nome': 'Mariana Costa', 'nivel': 30, 'xp': 7500},
    ],
    'Peito': [
      {'nome': 'João Pedro', 'nivel': 20, 'xp': 4500},
      {'nome': 'Carlos Silva', 'nivel': 18, 'xp': 4100},
      {'nome': 'Ana Oliveira', 'nivel': 15, 'xp': 3200},
    ],
    'Costas': [
      {'nome': 'Carlos Silva', 'nivel': 22, 'xp': 5100},
      {'nome': 'Mariana Costa', 'nivel': 19, 'xp': 4300},
      {'nome': 'Lucas Santos', 'nivel': 16, 'xp': 3500},
    ],
    'Pernas': [
      {'nome': 'Ana Oliveira', 'nivel': 25, 'xp': 6000},
      {'nome': 'Carlos Silva', 'nivel': 21, 'xp': 4800},
      {'nome': 'Lucas Santos', 'nivel': 18, 'xp': 4000},
    ],
    'Braços': [
      {'nome': 'Lucas Santos', 'nivel': 22, 'xp': 5200},
      {'nome': 'João Pedro', 'nivel': 19, 'xp': 4400},
      {'nome': 'Ana Oliveira', 'nivel': 17, 'xp': 3800},
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categorias.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Ranking',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFFFC107),
          indicatorWeight: 3,
          tabs: _categorias.map((cat) => Tab(text: cat)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _categorias.map((cat) {
          final lista = _rankings[cat] ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final usuario = lista[index];
              final int posicao = index + 1;

              Color? medalColor;
              if (posicao == 1) medalColor = const Color(0xFFFFD700); // Ouro
              else if (posicao == 2) medalColor = const Color(0xFFC0C0C0); // Prata
              else if (posicao == 3) medalColor = const Color(0xFFCD7F32); // Bronce

              return Card(
                elevation: 0,
                color: Colors.grey[100],
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: medalColor ?? Colors.grey[300],
                    child: Text(
                      '#$posicao',
                      style: TextStyle(
                        color: medalColor != null ? Colors.black : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    usuario['nome'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Nível ${usuario['nivel']}'),
                  trailing: Text(
                    '${usuario['xp']} XP',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFC107),
                      fontSize: 15,
                    ),
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}