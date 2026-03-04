import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Core do Firebase
import 'package:firebase_auth/firebase_auth.dart'; // Autenticação
import 'firebase_options.dart'; // Suas configurações geradas

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase antes de rodar o app
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema Boutique',
      color: Colors.deepPurple,
      home: LoginLoja(),
    ),
  );
}

// ==========================================
// 1. CLASSE DE VALIDAÇÃO
// ==========================================
class Validacao {
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'E-mail obrigatório';
    }
    if (!value.contains('@')) {
      return 'E-mail inválido';
    }
    return null;
  }

  static String? senha(String? value) {
    if (value == null || value.isEmpty) {
      return 'Senha obrigatória';
    }
    if (value.length < 6) {
      return 'Mínimo de 6 caracteres';
    }
    return null;
  }

  static String? confirmarSenha(String? confirmacao, String senhaOriginal) {
    if (confirmacao == null || confirmacao.isEmpty) {
      return 'Confirme sua senha';
    }
    if (confirmacao != senhaOriginal) {
      return 'As senhas não conferem';
    }
    return null;
  }

  static String? nome(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nome obrigatório';
    }
    if (value.split(' ').length < 2) {
      return 'Digite nome e sobrenome';
    }
    return null;
  }
}

// ==========================================
// 2. TELA DE LOGIN (Com Firebase)
// ==========================================
class LoginLoja extends StatefulWidget {
  const LoginLoja({super.key});
  @override
  State<LoginLoja> createState() => _LoginLojaState();
}

class _LoginLojaState extends State<LoginLoja> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isObscure = true;

  // Função de Login Real com Firebase
  Future<void> _fazerLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Tenta fazer login no Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (mounted) {
        // Sucesso! Vai para o Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardLoja()),
        );
      }
    } on FirebaseAuthException catch (e) {
      // Tratamento de Erros (Senha errada, usuário não encontrado, etc)
      String mensagemErro = "Erro ao fazer login";

      if (e.code == 'user-not-found') {
        mensagemErro = "E-mail não cadastrado.";
      } else if (e.code == 'wrong-password') {
        mensagemErro = "Senha incorreta.";
      } else if (e.code == 'invalid-credential') {
        mensagemErro = "E-mail ou senha inválidos.";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensagemErro), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF880E4F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const Icon(
                          Icons.storefront,
                          size: 80,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Fashion Store",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Gestão de Vendas",
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 30),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: "E-mail",
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: Validacao.email,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _isObscure,
                          decoration: InputDecoration(
                            labelText: "Senha",
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () =>
                                  setState(() => _isObscure = !_isObscure),
                            ),
                          ),
                          validator: Validacao.senha,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _fazerLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text("ACESSAR LOJA"),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CadastroLoja(),
                              ),
                            );
                          },
                          child: const Text(
                            "Nova funcionária? Cadastre-se",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. TELA PRINCIPAL (DASHBOARD - Com Logout)
// ==========================================
class DashboardLoja extends StatelessWidget {
  const DashboardLoja({super.key});

  @override
  Widget build(BuildContext context) {
    // Pega o usuário atual logado para mostrar o e-mail (opcional)
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Painel da Loja"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () async {
              // LOGOUT REAL DO FIREBASE
              await FirebaseAuth.instance.signOut();

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginLoja()),
                );
              }
            },
            tooltip: "Sair",
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text("Usuário Logado"),
              // Mostra o e-mail real do usuário logado
              accountEmail: Text(user?.email ?? "sem email"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.face_3, size: 40, color: Colors.deepPurple),
              ),
              decoration: const BoxDecoration(color: Colors.deepPurple),
            ),
            ListTile(
              leading: const Icon(Icons.sell),
              title: const Text('Minhas Vendas'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2),
              title: const Text('Estoque'),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: Container(
        color: const Color(0xFFF3E5F5),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Visão Geral",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.3,
                children: const [
                  _CardMenu(
                    icon: Icons.shopping_bag,
                    title: "Nova Venda",
                    color: Colors.pinkAccent,
                  ),
                  _CardMenu(
                    icon: Icons.checkroom,
                    title: "Catálogo",
                    color: Colors.purple,
                  ),
                  _CardMenu(
                    icon: Icons.people_alt,
                    title: "Clientes",
                    color: Colors.blueAccent,
                  ),
                  _CardMenu(
                    icon: Icons.attach_money,
                    title: "Caixa",
                    color: Colors.green,
                  ),
                  _CardMenu(
                    icon: Icons.inventory,
                    title: "Estoque",
                    color: Colors.orange,
                  ),
                  _CardMenu(
                    icon: Icons.bar_chart,
                    title: "Relatórios",
                    color: Colors.teal,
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

class _CardMenu extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _CardMenu({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Acessando $title...")));
        },
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 35, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. TELA DE CADASTRO (Com Firebase)
// ==========================================
class CadastroLoja extends StatefulWidget {
  const CadastroLoja({super.key});
  @override
  State<CadastroLoja> createState() => _CadastroLojaState();
}

class _CadastroLojaState extends State<CadastroLoja> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmaSenhaController = TextEditingController();
  bool _isLoading = false;

  // Função de Cadastro Real com Firebase
  Future<void> _fazerCadastro() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Cria o usuário no Firebase
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _senhaController.text.trim(),
      );

      // (Opcional) Aqui você poderia salvar o "Nome" no banco de dados
      // Mas por enquanto vamos só criar o login.

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Funcionária cadastrada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Volta para o login
      }
    } on FirebaseAuthException catch (e) {
      // Tratamento de Erros de Cadastro
      String mensagemErro = "Erro ao cadastrar";

      if (e.code == 'weak-password') {
        mensagemErro = "A senha é muito fraca.";
      } else if (e.code == 'email-already-in-use') {
        mensagemErro = "Este e-mail já está sendo usado.";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensagemErro), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastrar Funcionária"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF880E4F)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const Icon(
                          Icons.badge,
                          size: 60,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _nomeController,
                          decoration: InputDecoration(
                            labelText: "Nome da Funcionária",
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: Validacao.nome,
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: "E-mail Corporativo",
                            prefixIcon: const Icon(Icons.email),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: Validacao.email,
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _senhaController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: "Senha",
                            prefixIcon: const Icon(Icons.lock),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: Validacao.senha,
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: _confirmaSenhaController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: "Confirmar Senha",
                            prefixIcon: const Icon(Icons.lock_clock),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) => Validacao.confirmarSenha(
                            value,
                            _senhaController.text,
                          ),
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _fazerCadastro,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pinkAccent,
                              foregroundColor: Colors.white,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text("FINALIZAR CADASTRO"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
