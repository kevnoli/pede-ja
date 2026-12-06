# PedeJá — Avaliação II

Aplicativo Flutter de pedidos em restaurantes (tema da Avaliação I), agora com **back-end em serviços web mantidos em containers Docker**. O arquivo `recursos/jsons/restaurantes.json` e as imagens locais foram removidos: todos os dados vêm do back-end.

## Arquitetura

```
pede-ja/
├── lib/                    front-end Flutter
│   ├── api/servicos.dart   clientes HTTP dos serviços
│   └── telas/              listas de restaurantes e cardápios com lazy-loading
└── servicos/               back-end
    ├── docker-compose.yml
    ├── restaurantes/       serviço de restaurantes (Flask)
    ├── cardapio/           serviço de cardápio (Flask)
    ├── pedidos/            serviço de pedidos (Flask)
    ├── banco/pedeja.sql    estrutura e dados do MySQL
    ├── banco/pedeja_imagens.sql   imagens do catálogo de demonstração
    ├── imagens/            logotipos e fotos servidos pelo nginx
    └── dockerfiles/        imagens Docker (python e nginx)
```

Um serviço por container:

| Container | Função | Porta |
|---|---|---|
| `pedeja-restaurantes` | Python/Flask — lista de restaurantes | 6001 |
| `pedeja-cardapio` | Python/Flask — itens do cardápio de cada restaurante | 6002 |
| `pedeja-pedidos` | Python/Flask — registra pedidos finalizados | 6003 |
| `pedeja-banco` | MySQL 8.4 — banco `pedeja` | 6004 |
| `pedeja-arquivos` | nginx — servidor de imagens | 6005 |

### Endpoints

- `GET :6001/<ultimo_id>/<tamanho_pagina>` — próxima página de restaurantes (id maior que `ultimo_id`).
- `GET :6001/<id>` — um restaurante.
- `GET :6002/<restaurante>/<ultimo_id>/<tamanho_pagina>` — próxima página de itens do restaurante.
- `POST :6003/` com `{"email", "endereco", "itens": [ids]}` — registra o pedido. Preços e fretes são lidos do banco; o frete é cobrado uma vez por restaurante. Retorna `{id, subtotal, frete, total}`.
- `GET :6005/<arquivo>` — imagens.
- `GET /` em cada serviço Flask — descrição e versão.

### Lazy-loading

As listas de restaurantes e de itens usam paginação por cursor. O app pede uma página pequena (4 restaurantes ou 3 itens), guarda o `id` do último registro recebido e, quando a rolagem chega perto do fim, pede a próxima página a partir desse `id`. Uma página vazia indica o fim da lista. Se a página não preencher a tela, a próxima é buscada automaticamente. Puxar a lista para baixo recarrega desde o início. Em caso de falha de rede, a lista mostra o botão **Tentar novamente**.

Para ver as páginas sendo pedidas: `docker logs -f pedeja-restaurantes` enquanto rola a lista.

## Executar

Requisitos: Docker com Docker Compose, Flutter 3.50 ou superior e Android Studio (Android SDK e emulador).

1. **Back-end:**
   ```bash
   cd servicos
   docker compose up -d --build
   ```
   Na primeira execução, o MySQL cria o banco a partir de `banco/pedeja.sql`. Teste com `curl http://localhost:6001/0/4`.
2. **App:** na pasta `pede-ja`, execute `flutter pub get`, inicie o emulador Android (**Ctrl+Shift+P → Flutter: Launch Emulator** no VS Code) e pressione **F5** (ou `flutter run`).

O app acessa o computador pelo endereço `10.0.2.2`, que o emulador Android usa para chegar à máquina hospedeira. Em um aparelho físico na mesma rede, use `flutter run --dart-define=SERVIDOR=http://<ip-do-computador>`.

Para recriar o banco do zero (apaga os pedidos registrados): `docker compose down -v && docker compose up -d`.

## Funcionamento

1. **Restaurantes:** lista paginada vinda do serviço `restaurantes`. Após o login, exibe o endereço de entrega e os fretes.
2. **Cardápio:** itens paginados vindos do serviço `cardapio`, com fotos servidas pelo container `arquivos`. Usuários autenticados veem endereço e frete e podem adicionar itens ao carrinho. Itens sem foto mostram um ícone.
3. **Carrinho:** exibe itens, subtotal, frete e total. **Finalizar pedido** envia o pedido ao serviço `pedidos`, que grava no MySQL e devolve o número do pedido e o total calculado no servidor.

O app inicia deslogado. Toque no ícone de entrada e informe **mariosilva@gmail.com**, senha **123456**. O login continua fictício, como na Avaliação I. O logoff limpa o carrinho.

Os três primeiros restaurantes são os da Avaliação I. Os demais foram adicionados ao banco para demonstrar a paginação. Todos os restaurantes e pratos do catálogo têm imagens, com créditos em `servicos/imagens/FONTES.md`.

Se o banco já estiver inicializado a partir de uma versão anterior, execute o comando a seguir na pasta `servicos` para preencher os arquivos de imagem que faltam:

```bash
docker compose exec -T banco mysql -uroot -padmin < banco/pedeja_imagens.sql
```

Para ver os pedidos gravados:

```bash
docker exec pedeja-banco mysql -uroot -padmin --default-character-set=utf8mb4 pedeja -e "SELECT * FROM pedidos"
```
