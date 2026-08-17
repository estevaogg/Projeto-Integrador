import 'dart:async';
import 'package:flutter/material.dart';

class QuestoesPage extends StatefulWidget {
  const QuestoesPage({super.key});

  @override
  State<QuestoesPage> createState() => _QuestoesPageState();
}

class _QuestoesPageState extends State<QuestoesPage> {
  bool _quizIniciado = false;
  int _indicePerguntaAtual = 0;
  int _xpTotalGanho = 0;
  int? _opcaoSelecionada;
  bool _respondido = false;

  // Variáveis do Timer
  int _tempoRestante = 30;
  Timer? _timer;

  final List<Map<String, dynamic>> _perguntas = [
    {
      'pergunta': 'Qual destes benefícios está diretamente associado à prática regular de exercícios aeróbicos?',
      'opcoes': [
        'Aumento expressivo e isolado da flexibilidade dos dedos',
        'Melhora da saúde cardiovascular e respiratória',
        'Redução imediata e definitiva da necessidade de sono',
        'Substituição completa da ingestão de água por minerais'
      ],
      'correta': 1,
    },
    {
      'pergunta': 'O que é fundamental para a recuperação muscular após um treino de força intenso?',
      'opcoes': [
        'Dormir pouco para manter o corpo em alerta',
        'Evitar consumir qualquer tipo de proteína',
        'Descanso adequado e hidratação/alimentação balanceada',
        'Praticar o mesmo exercício exaustivamente sem parar'
      ],
      'correta': 2,
    },
    {
      'pergunta': 'Qual a principal função dos macronutrientes chamados proteínas na dieta de quem treina?',
      'opcoes': [
        'Construção e reparação dos tecidos musculares',
        'Congelamento rápido da gordura localizada',
        'Eliminação total de vitaminas do complexo B',
        'Aumento instantâneo da capacidade visual'
      ],
      'correta': 0,
    },
    {
      'pergunta': 'Por que o aquecimento antes do treino físico é considerado tão importante?',
      'opcoes': [
        'Para esgotar toda a energia antes do exercício principal',
        'Para preparar as articulações e aumentar o fluxo sanguíneo nos músculos',
        'Para diminuir a temperatura corporal rapidamente',
        'Não tem utilidade prática comprovada'
      ],
      'correta': 1,
    },
    {
      'pergunta': 'Além do condicionamento físico, qual outro aspecto a prática de exercícios físicos ajuda a melhorar significativamente?',
      'opcoes': [
        'A saúde mental, reduzindo o estresse e a ansiedade',
        'A habilidade de prever o clima da semana',
        'A capacidade de flutuar na água sem esforço',
        'A imunidade a qualquer tipo de vírus instantaneamente'
      ],
      'correta': 0,
    },
  ];

  void _iniciarQuiz() {
    setState(() {
      _quizIniciado = true;
      _indicePerguntaAtual = 0;
      _xpTotalGanho = 0;
    });
    _iniciarTimer();
  }

  void _iniciarTimer() {
    _timer?.cancel();
    setState(() {
      _tempoRestante = 30;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_tempoRestante > 0) {
        setState(() {
          _tempoRestante--;
        });
      } else {
        timer.cancel();
        if (!_respondido) {
          // Se o tempo acabar e não respondeu, conta como erro (ganha 2xp)
          _verificarResposta(-1);
        }
      }
    });
  }

  void _verificarResposta(int indiceOpcao) {
    if (_respondido) return;
    _timer?.cancel();

    setState(() {
      _opcaoSelecionada = indiceOpcao;
      _respondido = true;

      if (indiceOpcao == _perguntas[_indicePerguntaAtual]['correta']) {
        _xpTotalGanho += 10;
      } else {
        _xpTotalGanho += 2;
      }
    });
  }

  void _proximaPergunta() {
    setState(() {
      if (_indicePerguntaAtual < _perguntas.length - 1) {
        _indicePerguntaAtual++;
        _opcaoSelecionada = null;
        _respondido = false;
        _iniciarTimer();
      } else {
        _indicePerguntaAtual++; // Vai para a tela de conclusão
      }
    });
  }

  void _reiniciarFluxo() {
    _timer?.cancel();
    setState(() {
      _quizIniciado = false;
      _indicePerguntaAtual = 0;
      _xpTotalGanho = 0;
      _opcaoSelecionada = null;
      _respondido = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool finalizou = _indicePerguntaAtual >= _perguntas.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text(
          'Desafio de Questões',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: !_quizIniciado
            ? Center(
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(15),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 70,
                        color: Color(0xFFFFD700),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pronto para o Desafio?',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Responda a 5 perguntas sobre saúde e exercícios. Você tem 30 segundos por questão.\n\n• Acerto: +10 XP\n• Erro / Tempo esgotado: +2 XP',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _iniciarQuiz,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD700),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Vamos Começar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : finalizou
                ? Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(15),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            size: 70,
                            color: Color(0xFFFFD700),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Desafio Concluído!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Você acumulou um total de:',
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '+$_xpTotalGanho XP',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _reiniciarFluxo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFD700),
                               foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Voltar ao Início',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Pergunta ${_indicePerguntaAtual + 1} de ${_perguntas.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _tempoRestante <= 5
                                      ? Colors.red.shade50
                                      : Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _tempoRestante <= 5
                                        ? Colors.red
                                        : Colors.orange,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.timer,
                                      size: 14,
                                      color: _tempoRestante <= 5
                                          ? Colors.red
                                          : Colors.orange[800],
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_tempoRestante}s',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _tempoRestante <= 5
                                            ? Colors.red
                                            : Colors.orange[800],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700).withAlpha(50),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'XP: $_xpTotalGanho',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(10),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          _perguntas[_indicePerguntaAtual]['pergunta'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: ListView.builder(
                          itemCount: 4,
                          itemBuilder: (context, index) {
                            final opcaoTexto =
                                _perguntas[_indicePerguntaAtual]['opcoes'][index];
                            final int respostaCorreta =
                                _perguntas[_indicePerguntaAtual]['correta'];

                            Color corFundo = Colors.white;
                            Color corBorda = Colors.grey.shade200;

                            if (_respondido) {
                              if (index == respostaCorreta) {
                                corFundo = Colors.green.shade50;
                                corBorda = Colors.green;
                              } else if (index == _opcaoSelecionada) {
                                corFundo = Colors.red.shade50;
                                corBorda = Colors.red;
                              }
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                onTap: () => _verificarResposta(index),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: corFundo,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: corBorda,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    opcaoTexto,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      fontWeight: _respondido &&
                                              (index == respostaCorreta ||
                                                  index == _opcaoSelecionada)
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (_respondido)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _proximaPergunta,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _indicePerguntaAtual == _perguntas.length - 1
                                  ? 'Ver Resultado Final'
                                  : 'Próxima Pergunta',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}