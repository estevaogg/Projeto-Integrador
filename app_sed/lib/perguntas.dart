import 'package:flutter/material.dart';
import 'PaginaCentral.dart';


class OnboardingQuestionsScreen extends StatefulWidget {
  const OnboardingQuestionsScreen({super.key});

  @override
  State<OnboardingQuestionsScreen> createState() =>
      _OnboardingQuestionsScreenState();
}

class _OnboardingQuestionsScreenState
    extends State<OnboardingQuestionsScreen> {
  final PageController _pageController = PageController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _obscurePassword = true;
  int _currentPage = 0;

  String? _tempoTreino;
  String? _tempoDisponivel;
  String? _objetivo;

  static const int totalPages = 4;

  // ============================================================
  // AVANÇAR PÁGINA
  // ============================================================

  void _nextPage() {
    if (_currentPage < totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // ============================================================
  // VOLTAR PÁGINA
  // ============================================================

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  // ============================================================
  // FINALIZAR CADASTRO
  // ============================================================

  void _finish() {
    if (!_formKey.currentState!.validate()) return;

    final String nome = _nameController.text.trim();

    final dados = {
      'nome': nome,
      'tempoTreino': _tempoTreino,
      'tempoDisponivel': _tempoDisponivel,
      'objetivo': _objetivo,
      'email': _emailController.text.trim(),
      'senha': _passwordController.text,
    };

    debugPrint('Dados cadastrados: $dados');

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => PaginaCentral(
          nomeUsuario: nome.isNotEmpty ? nome : 'Usuário',
          isNovoUsuario: true, // <--- FORÇA O PERFIL ZERADO
        ),
      ),
      (route) => false,
    );
  }

  // ============================================================
  // DESCARTAR CONTROLADORES
  // ============================================================

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // INTERFACE PRINCIPAL
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: _previousPage,
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ========================================================
            // BARRA DE PROGRESSO
            // ========================================================

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(
                value: (_currentPage + 1) / totalPages,
                minHeight: 6,
                backgroundColor: Colors.grey[200],
                color: const Color(0xFFFFC107),
                borderRadius: BorderRadius.circular(3),
              ),
            ),

            const SizedBox(height: 10),

            // ========================================================
            // PÁGINAS
            // ========================================================

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),

                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },

                children: [
                  // ==================================================
                  // PERGUNTA 1
                  // ==================================================

                  _QuestionPage(
                    title: 'Quanto tempo você treina?',
                    options: const [
                      'Nunca treinei / Sou iniciante',
                      'Menos de 6 meses',
                      'De 6 meses a 1 ano',
                      'Mais de 1 ano',
                    ],
                    selectedValue: _tempoTreino,
                    onSelected: (value) {
                      setState(() {
                        _tempoTreino = value;
                      });

                      _nextPage();
                    },
                  ),

                  // ==================================================
                  // PERGUNTA 2
                  // ==================================================

                  _QuestionPage(
                    title: 'Seu tempo disponível para treino:',
                    options: const [
                      '15 a 30 minutos',
                      '30 a 45 minutos',
                      '45 a 60 minutos',
                      'Mais de 1 hora',
                    ],
                    selectedValue: _tempoDisponivel,
                    onSelected: (value) {
                      setState(() {
                        _tempoDisponivel = value;
                      });

                      _nextPage();
                    },
                  ),

                  // ==================================================
                  // PERGUNTA 3
                  // ==================================================

                  _QuestionPage(
                    title: 'Qual o seu objetivo?',
                    options: const [
                      'Perder peso / Emagrecer',
                      'Ganhar massa muscular',
                      'Melhorar condicionamento',
                      'Manter a saúde e rotina',
                    ],
                    selectedValue: _objetivo,
                    onSelected: (value) {
                      setState(() {
                        _objetivo = value;
                      });

                      _nextPage();
                    },
                  ),

                  // ==================================================
                  // LOGIN / CADASTRO
                  // ==================================================

                  _LoginPage(
                    formKey: _formKey,
                    nameController: _nameController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    obscurePassword: _obscurePassword,

                    onTogglePassword: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },

                    onFinish: _finish,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ====================================================================
// PÁGINA DE PERGUNTA
// ====================================================================

class _QuestionPage extends StatelessWidget {
  final String title;
  final List<String> options;
  final String? selectedValue;
  final ValueChanged<String> onSelected;

  const _QuestionPage({
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ),

      child: Column(
        children: [
          const SizedBox(height: 24),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 36),

          Expanded(
            child: ListView.separated(
              itemCount: options.length,

              separatorBuilder: (_, __) {
                return const SizedBox(height: 16);
              },

              itemBuilder: (context, index) {
                final option = options[index];
                final selected = option == selectedValue;

                return SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: () {
                      onSelected(option);
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: selected
                          ? const Color(0xFFFFC107)
                          : Colors.grey[100],

                      foregroundColor: Colors.black,

                      elevation: 0,

                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),

                        side: BorderSide(
                          color: selected
                              ? const Color(0xFFFFC107)
                              : Colors.grey[300]!,
                        ),
                      ),
                    ),

                    child: Text(
                      option,
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ====================================================================
// PÁGINA DE LOGIN / CADASTRO
// ====================================================================

class _LoginPage extends StatelessWidget {
  final GlobalKey<FormState> formKey;

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  final bool obscurePassword;

  final VoidCallback onTogglePassword;
  final VoidCallback onFinish;

  const _LoginPage({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ),

      child: Form(
        key: formKey,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            const SizedBox(height: 30),

            // ========================================================
            // TÍTULO
            // ========================================================

            const Text(
              'Crie sua conta para finalizar',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Preencha seus dados de acesso abaixo',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 36),

            // ========================================================
            // NOME DO USUÁRIO
            // ========================================================

            TextFormField(
              controller: nameController,

              keyboardType: TextInputType.name,

              textCapitalization: TextCapitalization.words,

              decoration: InputDecoration(
                labelText: 'Nome do Usuário',
                hintText: 'Digite seu nome',

                prefixIcon: const Icon(
                  Icons.person_outline,
                  color: Colors.black54,
                ),

                filled: true,
                fillColor: Colors.grey[100],

                border: _inputBorder(),
                focusedBorder: _focusedBorder(),
              ),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe seu nome';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            // ========================================================
            // E-MAIL
            // ========================================================

            TextFormField(
              controller: emailController,

              keyboardType: TextInputType.emailAddress,

              decoration: InputDecoration(
                labelText: 'E-mail',
                hintText: 'seuemail@exemplo.com',

                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Colors.black54,
                ),

                filled: true,
                fillColor: Colors.grey[100],

                border: _inputBorder(),
                focusedBorder: _focusedBorder(),
              ),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe seu e-mail';
                }

                if (!value.contains('@')) {
                  return 'Informe um e-mail válido';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            // ========================================================
            // SENHA
            // ========================================================

            TextFormField(
              controller: passwordController,

              obscureText: obscurePassword,

              decoration: InputDecoration(
                labelText: 'Senha',

                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: Colors.black54,
                ),

                suffixIcon: IconButton(
                  onPressed: onTogglePassword,

                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,

                    color: Colors.black54,
                  ),
                ),

                filled: true,
                fillColor: Colors.grey[100],

                border: _inputBorder(),
                focusedBorder: _focusedBorder(),
              ),

              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Informe sua senha';
                }

                if (value.length < 6) {
                  return 'A senha precisa ter pelo menos 6 caracteres';
                }

                return null;
              },
            ),

            const SizedBox(height: 36),

            // ========================================================
            // BOTÃO TERMINAR
            // ========================================================

            ElevatedButton(
              onPressed: onFinish,

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                foregroundColor: Colors.black,

                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                ),

                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: const Text(
                'TERMINAR',

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // BORDA NORMAL
  // ================================================================

  OutlineInputBorder _inputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );
  }

  // ================================================================
  // BORDA QUANDO SELECIONADO
  // ================================================================

  OutlineInputBorder _focusedBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),

      borderSide: const BorderSide(
        color: Color(0xFFFFC107),
        width: 2,
      ),
    );
  }
}