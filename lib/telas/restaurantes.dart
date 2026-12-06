// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/servicos.dart';
import '../gerenciador_estado.dart';
import '../componentes/controle_usuario.dart';

const TAMANHO_PAGINA_RESTAURANTES = 4;

class Restaurantes extends StatefulWidget {
  const Restaurantes({super.key});

  @override
  State<Restaurantes> createState() => _RestaurantesState();
}

class _RestaurantesState extends State<Restaurantes> {
  final _servico = ServicoRestaurantes();
  final _rolagem = ScrollController();
  final _restaurantes = <Map<String, dynamic>>[];
  int _ultimoId = 0;
  int _geracao = 0;
  bool _carregando = false;
  bool _fim = false;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    _rolagem.addListener(() {
      if (_rolagem.position.extentAfter <= 200) _carregarRestaurantes();
    });
    _carregarRestaurantes();
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  Future<void> _carregarRestaurantes() async {
    if (_carregando || _fim || _erro) return;
    final geracao = _geracao;
    setState(() => _carregando = true);
    try {
      final pagina = List<Map<String, dynamic>>.from(
        await _servico.getRestaurantes(_ultimoId, TAMANHO_PAGINA_RESTAURANTES),
      );
      if (!mounted || geracao != _geracao) return;
      final ultimoId = pagina.isEmpty ? _ultimoId : pagina.last['id'] as int;
      setState(() {
        _restaurantes.addAll(pagina);
        _ultimoId = ultimoId;
        _fim = pagina.isEmpty;
        _carregando = false;
      });
      if (_fim) return;

      // Completa a tela quando a página ainda não permite rolar.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            geracao == _geracao &&
            _rolagem.hasClients &&
            _rolagem.position.maxScrollExtent <= 0) {
          _carregarRestaurantes();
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

  Future<void> _recarregarRestaurantes() {
    // Ignora respostas de requisições iniciadas antes da atualização.
    _geracao++;
    _restaurantes.clear();
    _ultimoId = 0;
    _carregando = false;
    _fim = false;
    _erro = false;
    return _carregarRestaurantes();
  }

  Widget _rodape() {
    if (_erro) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Não foi possível carregar os restaurantes.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
              onPressed: () {
                _erro = false;
                _carregarRestaurantes();
              },
            ),
          ],
        ),
      );
    }
    if (_restaurantes.isEmpty && _fim) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Nenhum restaurante disponível.')),
      );
    }
    if (_restaurantes.isNotEmpty && _carregando) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const SizedBox(height: 24);
  }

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
            child: Stack(
              fit: StackFit.expand,
              children: [
                RefreshIndicator(
                  onRefresh: _recarregarRestaurantes,
                  child: ListView.separated(
                    controller: _rolagem,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _restaurantes.length + 1,
                    separatorBuilder: (context, index) =>
                        index < _restaurantes.length - 1
                        ? const Divider()
                        : const SizedBox.shrink(),
                    itemBuilder: (context, index) {
                      if (index == _restaurantes.length) return _rodape();
                      final local = _restaurantes[index];
                      return ListTile(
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
                      );
                    },
                  ),
                ),
                if (_carregando && _restaurantes.isEmpty)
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
