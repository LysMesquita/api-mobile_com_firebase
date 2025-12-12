import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_edit_tarefa.dart';

class TarefasPage extends StatefulWidget {
  const TarefasPage({super.key});

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  List tarefas = [];
  bool carregando = true;

  Future<void> carregarTarefas() async {
    setState(() => carregando = true);
    try {
      final url = Uri.parse("http://localhost:3000/tarefas");
      final resp = await http.get(url);
      if (resp.statusCode == 200) {
        setState(() => tarefas = jsonDecode(resp.body));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ${resp.statusCode}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      setState(() => carregando = false);
    }
  }

  Future<void> deletarTarefa(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('Deseja realmente deletar esta tarefa?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Não')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final resp = await http.delete(Uri.parse('http://localhost:3000/tarefas/$id'));
      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarefa deletada')));
        await carregarTarefas();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ${resp.statusCode}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    carregarTarefas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Minhas Tarefas"),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : tarefas.isEmpty
              ? const Center(child: Text('Nenhuma tarefa encontrada'))
              : RefreshIndicator(
                  onRefresh: carregarTarefas,
                  child: ListView.builder(
                    itemCount: tarefas.length,
                    itemBuilder: (context, index) {
                      final t = tarefas[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(t['titulo'] ?? 'Sem título'),
                          subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t['descricao'] ?? ''),
                                const SizedBox(height: 4),
                                Text('Entrega: ${t['data_entrega'] ?? '-'} • Status: ${t['status'] ?? '-'}',
                                    style: const TextStyle(fontSize: 12)),
                              ]),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'editar') {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddEditTarefaPage(tarefa: t),
                                  ),
                                );
                                if (result == true) await carregarTarefas();
                              } else if (value == 'deletar') {
                                await deletarTarefa(t['id']);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'editar', child: Text('Editar')),
                              const PopupMenuItem(value: 'deletar', child: Text('Deletar')),
                            ],
                          ),
                          onTap: () async {
                            // abre editar ao tocar na linha
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddEditTarefaPage(tarefa: t),
                              ),
                            );
                            if (result == true) await carregarTarefas();
                          },
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTarefaPage()),
          );
          if (result == true) await carregarTarefas();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
