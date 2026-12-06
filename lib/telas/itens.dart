// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/servicos.dart';
import '../gerenciador_estado.dart';
import '../componentes/controle_usuario.dart';

const TAMANHO_PAGINA_ITENS = 3;

class Itens extends StatefulWidget {
  const Itens({super.key});

  @override
  State<Itens> createState() => _ItensState();
}

class _ItensState extends State<Itens> {
  final _servico = ServicoCardapio();
  final _rolagem = ScrollController();
  final _itens = <Map<String, dynamic>>[];
  int _ultimoId = 0;
  int _geracao = 0;
  bool _carregando = false;
  bool _fim = false;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    _rolagem.addListener(() {
      if (_rolagem.position.extentAfter <= 200) _carregarItens();
    });
    _carregarItens();
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  Future<void> _carregarItens() async {
    if (_carregando || _fim || _erro) return;
    final geracao = _geracao;
    final idRestaurante =
        context.read<GerenciadorEstado>().restaurante!['id'] as int;
    setState(() => _carregando = true);
    try {
      final pagina = List<Map<String, dynamic>>.from(
        await _servico.getItens(idRestaurante, _ultimoId, TAMANHO_PAGINA_ITENS),
      );
      if (!mounted || geracao != _geracao) return;
      final ultimoId = pagina.isEmpty ? _ultimoId : pagina.last['id'] as int;
      setState(() {
        _itens.addAll(pagina);
        _ultimoId = ultimoId;
        _fim = pagina.isEmpty;
        _carregando = false;
      });
      if (_fim) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            geracao == _geracao &&
            _rolagem.hasClients &&
            _rolagem.position.maxScrollExtent <= 0) {
          _carregarItens();
        }
      });
    } catch (_) {
      if (!mounted || geracao != _geracao) return;
      setState(() {
        _carregando = false;
        _erro = true;
      });
    }
  }

  Future<void> _recarregarItens() {
    _geracao++;
    _itens.clear();
    _ultimoId = 0;
    _carregando = false;
    _fim = false;
    _erro = false;
    return _carregarItens();
  }

  Widget _rodape() {
    if (_erro) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Não foi possível carregar o cardápio.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
              onPressed: () {
                _erro = false;
                _carregarItens();
              },
            ),
          ],
        ),
      );
    }
    if (_itens.isEmpty && _fim) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Este restaurante ainda não tem itens.')),
      );
    }
    if (_itens.isNotEmpty && _carregando) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const SizedBox(height: 24);
  }

  Widget _cartaoItem(
    BuildContext context,
    GerenciadorEstado estado,
    Map<String, dynamic> item,
  ) {
    return Column(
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
                    content: Text('${item['nome']} adicionado ao carrinho.'),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<GerenciadorEstado>();
    final restaurante = estado.restaurante!;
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                RefreshIndicator(
                  onRefresh: _recarregarItens,
                  child: ListView.separated(
                    controller: _rolagem,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _itens.length + 1,
                    separatorBuilder: (context, index) =>
                        index < _itens.length - 1
                        ? const Divider(height: 32)
                        : const SizedBox.shrink(),
                    itemBuilder: (context, index) => index < _itens.length
                        ? _cartaoItem(context, estado, _itens[index])
                        : _rodape(),
                  ),
                ),
                if (_carregando && _itens.isEmpty)
                  const IgnorePointer(
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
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
