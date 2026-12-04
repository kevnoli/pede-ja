// ignore_for_file: constant_identifier_names
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../usuario.dart';

// 10.0.2.2 é o endereço da máquina hospedeira visto de dentro do emulador Android.
// Para um aparelho físico, execute com --dart-define=SERVIDOR=http://<ip-do-computador>.
const URL_SERVIDOR = String.fromEnvironment(
  'SERVIDOR',
  defaultValue: 'http://10.0.2.2',
);

const URL_RESTAURANTES = '$URL_SERVIDOR:6001';
const URL_CARDAPIO = '$URL_SERVIDOR:6002';
const URL_PEDIDOS = '$URL_SERVIDOR:6003';
const URL_ARQUIVOS = '$URL_SERVIDOR:6005';

const TEMPO_LIMITE = Duration(seconds: 10);

List<dynamic> _lista(http.Response resposta, String erro) {
  if (resposta.statusCode != 200) throw Exception(erro);
  return jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
}

class ServicoRestaurantes {
  // Página de restaurantes com id maior que [ultimoId].
  Future<List<dynamic>> getRestaurantes(int ultimoId, int tamanhoPagina) async {
    final resposta = await http
        .get(Uri.parse('$URL_RESTAURANTES/$ultimoId/$tamanhoPagina'))
        .timeout(TEMPO_LIMITE);
    return _lista(resposta, 'erro ao buscar restaurantes');
  }
}

class ServicoCardapio {
  // Página de itens do restaurante com id maior que [ultimoId].
  Future<List<dynamic>> getItens(
    int restaurante,
    int ultimoId,
    int tamanhoPagina,
  ) async {
    final resposta = await http
        .get(Uri.parse('$URL_CARDAPIO/$restaurante/$ultimoId/$tamanhoPagina'))
        .timeout(TEMPO_LIMITE);
    return _lista(resposta, 'erro ao buscar o cardápio');
  }
}

class ServicoPedidos {
  // Registra o pedido e devolve {id, subtotal, frete, total} calculados no servidor.
  Future<Map<String, dynamic>> finalizar(
    Usuario usuario,
    List<int> itens,
  ) async {
    final resposta = await http
        .post(
          Uri.parse('$URL_PEDIDOS/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': usuario.email,
            'endereco': usuario.endereco,
            'itens': itens,
          }),
        )
        .timeout(TEMPO_LIMITE);
    if (resposta.statusCode != 201) {
      throw Exception('erro ao finalizar o pedido');
    }
    return jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
  }
}

String formatarURLArquivos(String arquivo) => '$URL_ARQUIVOS/$arquivo';
