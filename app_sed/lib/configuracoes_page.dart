import 'package:flutter/material.dart';

class ConfiguracoesPage extends StatefulWidget {
  final String nomeAtual;
  final String emailAtual;
  final Function(String novoNome, String novoEmail, String idioma, bool notificacoes) onSalvar;

  const ConfiguracoesPage({
    super.key,
    required this.nomeAtual,
    this.emailAtual = 'usuario@exemplo.com',
    required this.onSalvar,
  });

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _emailController;
  String _idiomaSelecionado = 'Português';
  bool _notificacoesAtivas = true;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.nomeAtual);
    _emailController = TextEditingController(text: widget.emailAtual);
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _salvarAlteracoes() {
    if (!_formKey.currentState!.validate()) return;

    final novoNome = _nomeController.text.trim();
    final novoEmail = _emailController.text.trim();

    widget.onSalvar(novoNome, novoEmail, _idiomaSelecionado, _notificacoesAtivas);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configurações salvas com sucesso!'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Configurações',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // FOTO DE PERFIL
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFFFFC107),
                    child: Icon(Icons.person, size: 60, color: Colors.black),
                  ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.black,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Alterar foto de perfil')),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // CAMPO NOME
              TextFormField(
                controller: _nomeController,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Por favor, informe seu nome';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // CAMPO EMAIL
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Por favor, informe seu e-mail';
                  }
                  if (!val.contains('@')) {
                    return 'Informe um e-mail válido';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: const Icon(Icons.email_outlined),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // SELEÇÃO DE IDIOMA
              DropdownButtonFormField<String>(
                value: _idiomaSelecionado,
                decoration: InputDecoration(
                  labelText: 'Idioma do Aplicativo',
                  prefixIcon: const Icon(Icons.language),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: ['Português', 'English', 'Español']
                    .map((idioma) => DropdownMenuItem(
                          value: idioma,
                          child: Text(idioma),
                        ))
                    .toList(),
                onChanged: (novoIdioma) {
                  if (novoIdioma != null) {
                    setState(() => _idiomaSelecionado = novoIdioma);
                  }
                },
              ),
              const SizedBox(height: 16),

              // NOTIFICAÇÕES
              SwitchListTile(
                title: const Text('Notificações push'),
                subtitle: const Text('Lembretes de treinos diários'),
                value: _notificacoesAtivas,
                activeColor: const Color(0xFFFFC107),
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() => _notificacoesAtivas = val);
                },
              ),

              const SizedBox(height: 32),

              // BOTÃO SALVAR
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvarAlteracoes,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Salvar Alterações',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}