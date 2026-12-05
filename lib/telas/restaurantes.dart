// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/servicos.dart';
import '../gerenciador_estado.dart';
import '../componentes/controle_usuario.dart';
import '../componentes/lista_paginada.dart';

const TAMANHO_PAGINA_RESTAURANTES = 4;

class Restaurantes extends StatelessWidget {
  const Restaurantes({super.key});

  static final _servico = ServicoRestaurantes();

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<GerenciadorEstado>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('PedeJá'),
        actions: const [ControleUsuario()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Restaurantes',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                if (estado.usuario != null)
                  Text('Entregar em: ${estado.usuario!.endereco}'),
                Text(
                  estado.usuario == null
                      ? 'Escolha onde comer. Entre para fazer seu pedido.'
                      : 'Olá, ${estado.usuario!.nome}! Escolha onde pedir.',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListaPaginada(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              mensagemVazia: 'Nenhum restaurante disponível.',
              mensagemErro: 'Não foi possível carregar os restaurantes.',
              buscarPagina: (ultimoId) => _servico.getRestaurantes(
                ultimoId,
                TAMANHO_PAGINA_RESTAURANTES,
              ),
              construirSeparador: (context, index) => const Divider(),
              construirItem: (context, local) => ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                leading: _Logo(local),
                title: Text(local['nome'] as String),
                subtitle: estado.usuario == null
                    ? null
                    : Text(
                        'Frete: R\$ ${(local['frete'] as num).toStringAsFixed(2).replaceAll('.', ',')}',
                      ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => estado.exibirItens(local),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final Map<String, dynamic> local;

  const _Logo(this.local);

  @override
  Widget build(BuildContext context) {
    final logo = local['logo'] as String;
    final inicial = Text((local['nome'] as String).substring(0, 1));
    return CircleAvatar(
      child: logo.isEmpty
          ? inicial
          : Image.network(
              formatarURLArquivos(logo),
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, erro, pilha) => inicial,
            ),
    );
  }
}
