// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const AcademiaApp());
}

class AcademiaApp extends StatelessWidget {
  const AcademiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ListaPage(),
    );
  }
}

class Registro {
  final String aluno;
  final String modalidade;
  final String turno;

  const Registro({
    required this.aluno,
    required this.modalidade,
    required this.turno,
  });
}

class ListaPage extends StatefulWidget {
  const ListaPage({super.key});

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  final List<Registro> _registros = [];

  Future<void> _adicionar() async {
    final novo = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(builder: (_) => const FormPage()),
    );
    if (novo != null) {
      setState(() => _registros.add(novo));
    }
  }

  Future<void> _editar(int index) async {
    final editado = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(registro: _registros[index]),
      ),
    );
    if (editado != null) {
      setState(() => _registros[index] = editado);
    }
  }

  void _excluir(int index) {
    setState(() => _registros.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Academia'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: _registros.isEmpty
          ? const Center(
              child: Text(
                'Nenhum registro cadastrado.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.separated(
              itemCount: _registros.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final r = _registros[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(r.aluno),
                  subtitle: Text('${r.modalidade} • ${r.turno}'),
                  onTap: () => _editar(index),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Excluir',
                    onPressed: () => _excluir(index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _adicionar,
        tooltip: 'Novo registro',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class FormPage extends StatefulWidget {
  final Registro? registro;

  const FormPage({super.key, this.registro});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _alunoController;
  late final TextEditingController _modalidadeController;
  late final TextEditingController _turnoController;

  bool get _editando => widget.registro != null;

  @override
  void initState() {
    super.initState();
    _alunoController = TextEditingController(text: widget.registro?.aluno);
    _modalidadeController =
        TextEditingController(text: widget.registro?.modalidade);
    _turnoController = TextEditingController(text: widget.registro?.turno);
  }

  @override
  void dispose() {
    _alunoController.dispose();
    _modalidadeController.dispose();
    _turnoController.dispose();
    super.dispose();
  }

  String? _validar(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Registro(
        aluno: _alunoController.text.trim(),
        modalidade: _modalidadeController.text.trim(),
        turno: _turnoController.text.trim(),
      ),
    );
  }

  Widget _campo(TextEditingController controller, String label, IconData icon,
      {TextInputAction action = TextInputAction.next}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        textInputAction: action,
        validator: _validar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar registro' : 'Novo registro'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _campo(_alunoController, 'Aluno', Icons.person),
            _campo(_modalidadeController, 'Modalidade', Icons.fitness_center),
            _campo(_turnoController, 'Turno', Icons.schedule,
                action: TextInputAction.done),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
