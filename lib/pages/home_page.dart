import 'package:flutter/material.dart';
import 'package:frontend/services/api_service.dart';

class HomePage extends StatefulWidget {
  final String token;

  const HomePage({
    super.key,
    required this.token,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final pesquisaController = TextEditingController();

  List<dynamic> resultados = [];
  List<dynamic> selecionados = [];

  bool carregandoBusca = false;
  bool carregandoReceita = false;

  String categoria = 'Almoço';
  String tempoPreparo = 'Até 30 minutos';
  String tipoAlimentacao = 'Todas';

  Future<void> pesquisarIngrediente() async {
    final texto = pesquisaController.text.trim();

    if (texto.isEmpty) {
      setState(() {
        resultados = [];
      });
      return;
    }

    setState(() {
      carregandoBusca = true;
    });

    try {
      final dados = await ApiService.buscarIngredientes(texto);

      if (!mounted) return;

      setState(() {
        resultados = dados;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao buscar ingredientes.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          carregandoBusca = false;
        });
      }
    }
  }

  void adicionarIngrediente(dynamic ingrediente) {
    final jaAdicionado = selecionados.any(
      (item) =>
          item['id_ingrediente'] == ingrediente['id_ingrediente'],
    );

    if (!jaAdicionado) {
      setState(() {
        selecionados.add(ingrediente);
      });
    }
  }

  void removerIngrediente(dynamic ingrediente) {
    setState(() {
      selecionados.removeWhere(
        (item) =>
            item['id_ingrediente'] == ingrediente['id_ingrediente'],
      );
    });
  }

  Future<void> gerarReceita() async {
    if (selecionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecione pelo menos um ingrediente.',
          ),
        ),
      );
      return;
    }

    setState(() {
      carregandoReceita = true;
    });

    try {
      final nomesIngredientes = selecionados
          .map<String>(
            (item) => item['nome'].toString(),
          )
          .toList();

      final receita = await ApiService.gerarReceita(
        ingredientes: nomesIngredientes,
        categoria: categoria,
        tempoPreparo: tempoPreparo,
        tipoAlimentacao: tipoAlimentacao,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) {
          final ingredientes =
              receita['ingredientes'] as List<dynamic>? ?? [];

          final modoPreparo =
              receita['modo_preparo'] as List<dynamic>? ?? [];

          final nutricao =
              receita['informacoes_nutricionais']
                  as Map<String, dynamic>? ??
              {};

          return AlertDialog(
            title: Text(
              receita['titulo']?.toString() ??
                  'Receita gerada',
            ),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tempo: ${receita['tempo_preparo']} min',
                    ),
                    Text(
                      'Porções: ${receita['porcoes']}',
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Ingredientes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    ...ingredientes.map(
                      (item) => Text(
                        '• $item',
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Modo de preparo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    ...modoPreparo.asMap().entries.map(
                      (entry) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${entry.key + 1}. ${entry.value}',
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Informações nutricionais',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Calorias: ${nutricao['calorias'] ?? '-'}',
                    ),
                    Text(
                      'Proteínas: ${nutricao['proteinas'] ?? '-'}',
                    ),
                    Text(
                      'Gorduras: ${nutricao['gorduras'] ?? '-'}',
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível gerar a receita.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          carregandoReceita = false;
        });
      }
    }
  }

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Refeita'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: SizedBox(
            width: 700,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Quais ingredientes você tem?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: pesquisaController,
                  onSubmitted: (_) =>
                      pesquisarIngrediente(),
                  decoration: InputDecoration(
                    labelText: 'Pesquisar ingrediente',
                    prefixIcon:
                        const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed:
                          pesquisarIngrediente,
                      icon: const Icon(
                        Icons.arrow_forward,
                      ),
                    ),
                    border:
                        const OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                if (carregandoBusca)
                  const Center(
                    child:
                        CircularProgressIndicator(),
                  ),

                if (!carregandoBusca &&
                    resultados.isNotEmpty)
                  Card(
                    child: Column(
                      children: resultados.map((ingrediente) {
                        return ListTile(
                          title: Text(
                            ingrediente['nome'],
                          ),
                          subtitle: Text(
                            ingrediente['categoria'] ??
                                '',
                          ),
                          trailing: IconButton(
                            icon:
                                const Icon(Icons.add),
                            onPressed: () {
                              adicionarIngrediente(
                                ingrediente,
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                if (selecionados.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  const Text(
                    'Ingredientes selecionados',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        selecionados.map((ingrediente) {
                      return Chip(
                        label: Text(
                          ingrediente['nome'],
                        ),
                        onDeleted: () {
                          removerIngrediente(
                            ingrediente,
                          );
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 30),

                const Text(
                  'Filtros',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Café da manhã',
                      child: Text('Café da manhã'),
                    ),
                    DropdownMenuItem(
                      value: 'Almoço',
                      child: Text('Almoço'),
                    ),
                    DropdownMenuItem(
                      value: 'Jantar',
                      child: Text('Jantar'),
                    ),
                    DropdownMenuItem(
                      value: 'Lanche',
                      child: Text('Lanche'),
                    ),
                    DropdownMenuItem(
                      value: 'Sobremesa',
                      child: Text('Sobremesa'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        categoria = valor;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: tempoPreparo,
                  decoration: const InputDecoration(
                    labelText: 'Tempo de preparo',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Até 15 minutos',
                      child: Text('Até 15 minutos'),
                    ),
                    DropdownMenuItem(
                      value: 'Até 30 minutos',
                      child: Text('Até 30 minutos'),
                    ),
                    DropdownMenuItem(
                      value: 'Mais de 30 minutos',
                      child: Text(
                        'Mais de 30 minutos',
                      ),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        tempoPreparo = valor;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: tipoAlimentacao,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de alimentação',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Todas',
                      child: Text('Todas'),
                    ),
                    DropdownMenuItem(
                      value: 'Vegetariana',
                      child: Text('Vegetariana'),
                    ),
                    DropdownMenuItem(
                      value: 'Vegana',
                      child: Text('Vegana'),
                    ),
                    DropdownMenuItem(
                      value: 'Sem glúten',
                      child: Text('Sem glúten'),
                    ),
                    DropdownMenuItem(
                      value: 'Sem lactose',
                      child: Text('Sem lactose'),
                    ),
                    DropdownMenuItem(
                      value: 'Sem açúcar',
                      child: Text('Sem açúcar'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        tipoAlimentacao = valor;
                      });
                    }
                  },
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: carregandoReceita
                      ? null
                      : gerarReceita,
                  child: Padding(
                    padding:
                        const EdgeInsets.all(16),
                    child: carregandoReceita
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Gerar Receita',
                            style:
                                TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}