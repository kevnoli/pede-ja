import 'package:flutter/material.dart';

typedef BuscarPagina = Future<List<dynamic>> Function(int ultimoId);

// Lista com lazy-loading: busca a primeira página ao abrir e a próxima quando
// o usuário se aproxima do fim da rolagem. Cada página é pedida ao back-end
// informando o id do último registro já recebido.
class ListaPaginada extends StatefulWidget {
  final BuscarPagina buscarPagina;
  final Widget Function(BuildContext, Map<String, dynamic>) construirItem;
  final Widget Function(BuildContext, int) construirSeparador;
  final EdgeInsetsGeometry padding;
  final String mensagemVazia;
  final String mensagemErro;

  const ListaPaginada({
    super.key,
    required this.buscarPagina,
    required this.construirItem,
    required this.construirSeparador,
    required this.mensagemVazia,
    required this.mensagemErro,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<ListaPaginada> createState() => _ListaPaginadaState();
}

class _ListaPaginadaState extends State<ListaPaginada> {
  final ScrollController _rolagem = ScrollController();
  final List<Map<String, dynamic>> _registros = [];
  int _ultimoId = 0;
  bool _carregando = false;
  bool _fim = false;
  bool _erro = false;
  int _geracao = 0;

  @override
  void initState() {
    super.initState();
    _rolagem.addListener(() {
      final posicao = _rolagem.position;
      if (posicao.pixels >= posicao.maxScrollExtent - 200) _carregar();
    });
    _carregar();
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    if (_carregando || _fim || _erro) return;
    final geracao = _geracao;
    setState(() => _carregando = true);
    try {
      final pagina = await widget.buscarPagina(_ultimoId);
      if (!mounted || geracao != _geracao) return;
      setState(() {
        _registros.addAll(pagina.cast<Map<String, dynamic>>());
        if (pagina.isEmpty) {
          _fim = true;
        } else {
          _ultimoId = pagina.last['id'] as int;
        }
        _carregando = false;
      });
      // Se a página não encheu a tela, não há rolagem para disparar a próxima.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _rolagem.hasClients &&
            _rolagem.position.maxScrollExtent <= 0) {
          _carregar();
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

  void _tentarNovamente() {
    setState(() => _erro = false);
    _carregar();
  }

  Future<void> _recarregar() async {
    setState(() {
      _geracao++;
      _registros.clear();
      _ultimoId = 0;
      _carregando = false;
      _fim = false;
      _erro = false;
    });
    await _carregar();
  }

  Widget _rodape() {
    if (_erro) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(widget.mensagemErro, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
              onPressed: _tentarNovamente,
            ),
          ],
        ),
      );
    }
    if (_fim && _registros.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: Text(widget.mensagemVazia)),
      );
    }
    if (_fim) return const SizedBox(height: 24);
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _recarregar,
      child: ListView.separated(
        controller: _rolagem,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: _registros.length + 1,
        separatorBuilder: (context, index) => index < _registros.length - 1
            ? widget.construirSeparador(context, index)
            : const SizedBox.shrink(),
        itemBuilder: (context, index) => index < _registros.length
            ? widget.construirItem(context, _registros[index])
            : _rodape(),
      ),
    );
  }
}
