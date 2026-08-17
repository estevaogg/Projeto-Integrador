import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:xml/xml.dart' as xml;

// Imports das telas do aplicativo
import 'questoes.dart';
import 'exercicios_page.dart';
import 'rank_page.dart';
import 'configuracoes_page.dart';

class PaginaCentral extends StatefulWidget {
  final String nomeUsuario;
  final bool isNovoUsuario;

  const PaginaCentral({
    super.key,
    this.nomeUsuario = 'Iniciante',
    this.isNovoUsuario = true,
  });

  @override
  State<PaginaCentral> createState() => _PaginaCentralState();
}

class _PaginaCentralState extends State<PaginaCentral> {
  String? _musculoSelecionado;
  String? _rankSelecionado;
  String? _svgColoridoTratado;

  late int _nivelAtual;
  late int _xpAtual;
  late int _xpProximoNivel;
  late String _tempoExercicios;
  late int _diasSeguidos;
  late Map<String, String> muscleRanks;

  final Map<String, Color> rankColors = {
    'Sem Rank': const Color(0xFF424242),
    'Bronze': const Color(0xFF8B4513),
    'Prata': const Color(0xFF9E9E9E),
    'Ouro': const Color(0xFFFFD700),
    'Diamante': const Color(0xFF00BFFF),
    'Implacável': const Color(0xFF8A2BE2),
    'Absoluto': const Color(0xFFFF0000),
  };

  final Map<String, String> rankHexColors = {
    'Sem Rank': '#212121',
    'Bronze': '#8B4513',
    'Prata': '#9E9E9E',
    'Ouro': '#FFD700',
    'Diamante': '#00BFFF',
    'Implacável': '#8A2BE2',
    'Absoluto': '#FF0000',
  };

  @override
  void initState() {
    super.initState();
    _inicializarDadosUsuario();
    _prepararModeloColorido();
  }

  void _inicializarDadosUsuario() {
    if (widget.isNovoUsuario) {
      _nivelAtual = 0;
      _xpAtual = 0;
      _xpProximoNivel = 1000;
      _tempoExercicios = '0h 0m';
      _diasSeguidos = 0;

      muscleRanks = {
        'Cabeça / Trapézio': 'Sem Rank',
        'Peitoral': 'Sem Rank',
        'Deltoide Esquerdo': 'Sem Rank',
        'Deltoide Direito': 'Sem Rank',
        'Bíceps Esquerdo': 'Sem Rank',
        'Bíceps Direito': 'Sem Rank',
        'Antebraço Esquerdo': 'Sem Rank',
        'Antebraço Direito': 'Sem Rank',
        'Abdômen': 'Sem Rank',
        'Quadríceps Esquerdo': 'Sem Rank',
        'Quadríceps Direito': 'Sem Rank',
        'Panturrilha Esquerda': 'Sem Rank',
        'Panturrilha Direita': 'Sem Rank',
      };
    } else {
      _nivelAtual = 12;
      _xpAtual = 750;
      _xpProximoNivel = 1000;
      _tempoExercicios = '2h 45m';
      _diasSeguidos = 5;

      muscleRanks = {
        'Cabeça / Trapézio': 'Bronze',
        'Peitoral': 'Ouro',
        'Deltoide Esquerdo': 'Prata',
        'Deltoide Direito': 'Prata',
        'Bíceps Esquerdo': 'Prata',
        'Bíceps Direito': 'Prata',
        'Antebraço Esquerdo': 'Bronze',
        'Antebraço Direito': 'Bronze',
        'Abdômen': 'Prata',
        'Quadríceps Esquerdo': 'Ouro',
        'Quadríceps Direito': 'Ouro',
        'Panturrilha Esquerda': 'Bronze',
        'Panturrilha Direita': 'Bronze',
      };
    }
  }

  Future<void> _prepararModeloColorido() async {
    try {
      String rawSvg = await rootBundle.loadString('assets/corpo_humano.svg');

      String limpo = rawSvg
          .replaceAll(RegExp(r'<rect[^>]*\/?>', caseSensitive: false), '')
          .replaceAll(RegExp(r'<style[^>]*>[\s\S]*?<\/style>', caseSensitive: false), '');

      final document = xml.XmlDocument.parse(limpo);

      List<String> ordemCoresHex = [
        rankHexColors[muscleRanks['Cabeça / Trapézio']] ?? '#212121',
        rankHexColors[muscleRanks['Deltoide Esquerdo']] ?? '#212121',
        rankHexColors[muscleRanks['Peitoral']] ?? '#212121',
        rankHexColors[muscleRanks['Abdômen']] ?? '#212121',
        rankHexColors[muscleRanks['Bíceps Esquerdo']] ?? '#212121',
        rankHexColors[muscleRanks['Bíceps Direito']] ?? '#212121',
        rankHexColors[muscleRanks['Quadríceps Esquerdo']] ?? '#212121',
        rankHexColors[muscleRanks['Quadríceps Direito']] ?? '#212121',
        rankHexColors[muscleRanks['Panturrilha Esquerda']] ?? '#212121',
        rankHexColors[muscleRanks['Panturrilha Direita']] ?? '#212121',
      ];

      final paths = document.findAllElements('path').toList();

      for (int i = 0; i < paths.length; i++) {
        paths[i].removeAttribute('style');
        paths[i].removeAttribute('class');

        String hex = ordemCoresHex[i % ordemCoresHex.length];
        paths[i].setAttribute('fill', hex);
      }

      if (mounted) {
        setState(() {
          _svgColoridoTratado = document.toXmlString();
        });
      }
    } catch (e) {
      debugPrint('Erro ao preparar SVG: $e');
    }
  }

  void _selecionarMusculo(String? nome) {
    setState(() {
      _musculoSelecionado = nome;
      _rankSelecionado = nome != null ? muscleRanks[nome] : null;
    });
  }

  void _detectarCliqueAnatomico(Offset position, Size size) {
    final double pctX = position.dx / size.width;
    final double pctY = position.dy / size.height;

    if (pctX < 0.20 || pctX > 0.80) {
      _selecionarMusculo(null);
      return;
    }

    if (pctY >= 0.16 && pctY < 0.28) {
      if (pctX >= 0.38 && pctX <= 0.62) {
        _selecionarMusculo('Cabeça / Trapézio');
      } else {
        _selecionarMusculo(null);
      }
    } else if (pctY >= 0.28 && pctY < 0.36) {
      if (pctX >= 0.26 && pctX <= 0.38) {
        _selecionarMusculo('Deltoide Esquerdo');
      } else if (pctX >= 0.62 && pctX <= 0.74) {
        _selecionarMusculo('Deltoide Direito');
      } else if (pctX > 0.38 && pctX < 0.62) {
        _selecionarMusculo('Peitoral');
      } else {
        _selecionarMusculo(null);
      }
    } else if (pctY >= 0.36 && pctY < 0.44) {
      if (pctX >= 0.38 && pctX <= 0.62) {
        _selecionarMusculo('Peitoral');
      } else if (pctX >= 0.22 && pctX < 0.38) {
        _selecionarMusculo('Bíceps Esquerdo');
      } else if (pctX > 0.62 && pctX <= 0.78) {
        _selecionarMusculo('Bíceps Direito');
      } else {
        _selecionarMusculo(null);
      }
    } else if (pctY >= 0.44 && pctY < 0.54) {
      if (pctX >= 0.38 && pctX <= 0.62) {
        _selecionarMusculo('Abdômen');
      } else if (pctX >= 0.20 && pctX < 0.38) {
        _selecionarMusculo('Antebraço Esquerdo');
      } else if (pctX > 0.62 && pctX <= 0.80) {
        _selecionarMusculo('Antebraço Direito');
      } else {
        _selecionarMusculo(null);
      }
    } else if (pctY >= 0.54 && pctY < 0.70) {
      if (pctX >= 0.32 && pctX < 0.50) {
        _selecionarMusculo('Quadríceps Esquerdo');
      } else if (pctX >= 0.50 && pctX <= 0.68) {
        _selecionarMusculo('Quadríceps Direito');
      } else {
        _selecionarMusculo(null);
      }
    } else if (pctY >= 0.70 && pctY <= 0.86) {
      if (pctX >= 0.32 && pctX < 0.50) {
        _selecionarMusculo('Panturrilha Esquerda');
      } else if (pctX >= 0.50 && pctX <= 0.68) {
        _selecionarMusculo('Panturrilha Direita');
      } else {
        _selecionarMusculo(null);
      }
    } else {
      _selecionarMusculo(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color rankColor = _rankSelecionado != null
        ? (rankColors[_rankSelecionado] ?? const Color(0xFFFFD700))
        : const Color(0xFFFFD700);

    final double progressoNivel = _xpProximoNivel > 0 ? (_xpAtual / _xpProximoNivel) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Seu corpo',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Continue crescendo!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nível $_nivelAtual',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '$_xpAtual/$_xpProximoNivel XP',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.black,
                        width: 1.0,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: LinearProgressIndicator(
                        value: progressoNivel,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFFFD700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    _svgColoridoTratado == null
                        ? const Center(child: CircularProgressIndicator())
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final size = Size(constraints.maxWidth, constraints.maxHeight);
                              return GestureDetector(
                                onTapUp: (details) => _detectarCliqueAnatomico(
                                  details.localPosition,
                                  size,
                                ),
                                child: Center(
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.only(top: 28.0, bottom: 8.0),
                                    child: Transform.translate(
                                      offset: const Offset(18.0, 0),
                                      child: Transform.scale(
                                        scale: 1.55,
                                        child: SvgPicture.string(
                                          _svgColoridoTratado!,
                                          fit: BoxFit.contain,
                                          alignment: Alignment.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                    Positioned(
                      top: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withAlpha(51),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withAlpha(153),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          widget.nomeUsuario,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                    if (_musculoSelecionado != null)
                      Positioned(
                        bottom: 12,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(25),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: rankColor.withAlpha(38),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.fitness_center,
                                  color: rankColor,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _musculoSelecionado!,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Rank $_rankSelecionado',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: rankColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _selecionarMusculo(null),
                                icon: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.black54,
                                ),
                                label: const Text(
                                  'Fechar',
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  backgroundColor: Colors.grey.shade100,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Colors.black87,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tempo Treinado',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                _tempoExercicios,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            color: Colors.orange,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sequência',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                '$_diasSeguidos Dias',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNavigationBar(nomeUsuario: widget.nomeUsuario),
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  final String nomeUsuario;

  const _BottomNavigationBar({required this.nomeUsuario});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // 1. Questões
          _NavItem(
            icon: Icons.help_outline_rounded,
            label: 'Questões',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuestoesPage(),
                ),
              );
            },
          ),
          
          // 2. Exercícios
          _NavItem(
            icon: Icons.fitness_center,
            label: 'Exercícios',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExerciciosPage(
                    onTreinoConcluido: (int xpGanho, int tempoGasto) {},
                  ),
                ),
              );
            },
          ),

          // 3. Botão Home Central
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD700),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.home_rounded, color: Colors.black, size: 30),
            ),
          ),

          // 4. Troféus
          _NavItem(
            icon: Icons.emoji_events_outlined,
            label: 'Troféus',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RankPage(),
                ),
              );
            },
          ),

          // 5. Configurações (Ajustado para fornecer os 4 parâmetros exigidos pelo onSalvar)
          _NavItem(
            icon: Icons.settings_outlined,
            label: 'Config.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConfiguracoesPage(
                    nomeAtual: nomeUsuario,
                    onSalvar: (String param1, String param2, String param3, bool param4) {},
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: Colors.black54),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}