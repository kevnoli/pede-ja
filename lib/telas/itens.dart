// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/servicos.dart';
import '../gerenciador_estado.dart';
import '../componentes/controle_usuario.dart';
import '../componentes/lista_paginada.dart';

const TAMANHO_PAGINA_ITENS = 3;

class Itens extends StatelessWidget {
  const Itens({super.key});

  static final _servico = ServicoCardapio();

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<GerenciadorEstado>();
    final restaurante = estado.restaurante!;
    final idRestaurante = restaurante['id'] as int;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: estado.exibirRestaurantes,
        ),
        title: Text(restaurante['nome'] as String),
        actions: [
          if (estado.usuario != null)
            IconButton(
              tooltip: 'Carrinho',
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () {
                ScaffoldMessenger.of(context).clearSnackBars();
                estado.exibirCarrinho();
              },
            ),
          const ControleUsuario(),
        ],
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
                  'Cardápio',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                if (estado.usuario != null)
                  Text('Entregar em: ${estado.usuario!.endereco}'),
                if (estado.usuario != null)
                  Text(
                    'Frete: R\$ ${(restaurante['frete'] as num).toStringAsFixed(2).replaceAll('.', ',')}',
                  ),
                if (estado.usuario == null)
                  const Text('Entre para adicionar itens ao carrinho.'),
              ],
            ),
          ),
          Expanded(
            child: ListaPaginada(
              key: ValueKey(idRestaurante),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              mensagemVazia: 'Este restaurante ainda não tem itens.',
              mensagemErro: 'Não foi possível carregar o cardápio.',
              buscarPagina: (ultimoId) => _servico.getItens(
                idRestaurante,
                ultimoId,
                TAMANHO_PAGINA_ITENS,
              ),
              construirSeparador: (context, index) => const Divider(height: 32),
              construirItem: (context, item) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Foto(item),
                  const SizedBox(height: 12),
                  Text(
                    item['nome'] as String,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(item['descricao'] as String),
                  const SizedBox(height: 12),
                  Text(
                    'R\$ ${(item['preco'] as num).toStringAsFixed(2).replaceAll('.', ',')}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (estado.usuario != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FilledButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar ao carrinho'),
                        onPressed: () {
                          estado.adicionarItem(item);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${item['nome']} adicionado ao carrinho.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  final Map<String, dynamic> item;

  const _Foto(this.item);

  @override
  Widget build(BuildContext context) {
    final imagem = item['imagem'] as String;
    final semFoto = Container(
      width: double.infinity,
      height: 160,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.restaurant_menu,
        size: 48,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    if (imagem.isEmpty) return semFoto;
    return Image.network(
      formatarURLArquivos(imagem),
      width: double.infinity,
      height: 160,
      fit: BoxFit.cover,
      semanticLabel: item['nome'] as String,
      errorBuilder: (context, erro, pilha) => semFoto,
    );
  }
}
