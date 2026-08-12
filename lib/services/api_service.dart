import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<List<dynamic>> buscarIngredientes(String nome) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/ingredientes/buscar?nome=${Uri.encodeComponent(nome)}',
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Erro ao buscar ingredientes');
  }

  static Future<Map<String, dynamic>> gerarReceita({
    required List<String> ingredientes,
    required String categoria,
    required String tempoPreparo,
    required String tipoAlimentacao,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/receitas/gerar'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'ingredientes': ingredientes,
        'categoria': categoria,
        'tempo_preparo': tempoPreparo,
        'tipo_alimentacao': tipoAlimentacao,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Erro ao gerar receita: ${response.statusCode}',
    );
  }
}