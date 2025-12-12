import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddEditTarefaPage extends StatefulWidget {
  final Map? tarefa;
  const AddEditTarefaPage({super.key, this.tarefa});

  @override
  State<AddEditTarefaPage> createState() => _AddEditTarefaPageState();
}

class _AddEditTarefaPageState extends State<AddEditTarefaPage> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descricaoCtrl = TextEditingController();
  final _dataCtrl = TextEditingController();
  String status = "pendente";
  bool carregando = false;

  @override
  void initState() {
    super.initState();
    if (widget.tarefa != null) {
      _tituloCtrl.text = widget.tarefa!['titulo'] ?? '';
      _descricaoCtrl.text = widget.tarefa!['descricao'] ?? '';
      _dataCtrl.text = widget.tarefa!['data_entrega'] ?? '';
      status = widget.tarefa!['status'] ?? 'pendente';
    }
  }

  Future<void> salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => carregando = true);

    final corpo = {
      "titulo": _tituloCtrl.text,
      "descricao": _descricaoCtrl.text,
      "data_entrega": _dataCtrl.text,
      "status": status
    };

    try {
      http.Response resp;

      if (widget.tarefa == null) {
        resp = await http.post(
          Uri.parse('http://localhost:3000/tarefas'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(corpo),
        );
      } else {
        final id = widget.tarefa!['id'];
        resp = await http.put(
          Uri.parse('http://localhost:3000/tarefas/$id'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(corpo),
        );
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Erro ${resp.statusCode}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erro: $e")));
    } finally {
      setState(() => carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.tarefa != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Editar Tarefa" : "Adicionar Tarefa"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _tituloCtrl,
                      decoration: const InputDecoration(
                        labelText: "Título",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Digite o título" : null,
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _descricaoCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Descrição",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Digite a descrição" : null,
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _dataCtrl,
                      decoration: const InputDecoration(
                        labelText: "Data de entrega (YYYY-MM-DD)",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Digite a data" : null,
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField(
                      value: status,
                      decoration: const InputDecoration(
                        labelText: "Status",
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: "pendente", child: Text("Pendente")),
                        DropdownMenuItem(
                            value: "concluida", child: Text("Concluída")),
                      ],
                      onChanged: (v) => status = v!,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            carregando
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: salvar,
                      child: Text(
                          isEdit ? "Salvar Alterações" : "Criar Tarefa"),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
