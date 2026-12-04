# Roteiro do vídeo — PedeJá, Avaliação II (máx. 4 min)

Tempo estimado de fala: cerca de 3 min 30 s. Deixe antes o emulador aberto, os containers parados e um terminal pronto.

## 1. Tema (0:00–0:30)
**Tela:** app aberto na lista de restaurantes.

> Olá, sou o Kevin. Este é o PedeJá, o mesmo app da primeira avaliação: o usuário escolhe um restaurante, vê o cardápio, monta o carrinho e finaliza o pedido. Na primeira versão, restaurantes e cardápios vinham de um arquivo JSON dentro do app, e as imagens eram assets locais. Nesta versão, tudo isso vem de um back-end em containers Docker.

## 2. O que mudou no projeto (0:30–1:20)
**Tela:** VS Code, pasta `servicos` e `docker-compose.yml`.

> O back-end fica na pasta `servicos`. O docker-compose sobe cinco containers, um para cada serviço: três serviços web em Python com Flask — restaurantes, cardápio e pedidos —, um MySQL com o banco e um nginx que serve as imagens.

**Tela:** `banco/pedeja.sql`.

> Os dados do antigo JSON viraram as tabelas restaurantes e itens neste script, que o MySQL executa na primeira inicialização. Também criei tabelas para guardar os pedidos.

**Tela:** `lib/api/servicos.dart` e `git` mostrando `recursos/jsons` removido.

> No app, apaguei o JSON e as imagens locais. Este arquivo faz as requisições HTTP para cada serviço, e as imagens agora são carregadas com Image.network a partir do nginx.

## 3. Subindo o back-end (1:20–1:50)
**Tela:** terminal.

```bash
cd servicos
docker compose up -d --build
docker ps
curl http://localhost:6001/0/4
```

> Com um comando sobem os cinco containers. Testando o serviço de restaurantes, ele devolve os quatro primeiros em JSON.

## 4. Lazy-loading (1:50–2:40)
**Tela:** `lib/componentes/lista_paginada.dart`, depois o emulador lado a lado com `docker logs -f pedeja-restaurantes`.

> O lazy-loading está neste componente. O app pede uma página pequena e guarda o id do último registro. Quando a rolagem chega perto do fim, ele pede a próxima página a partir desse id. Se vier uma página vazia, a lista acabou.

**Ação:** reabrir o app e rolar a lista devagar.

> Repare no log: primeiro chega o pedido da página que começa no zero, e conforme eu rolo aparecem as páginas a partir do 4 e do 8. O mesmo acontece no cardápio, de três em três itens.

**Ação:** abrir "Tempero Baiano" e rolar o cardápio.

## 5. Pedido gravado no banco (2:40–3:20)
**Ação:** fazer login (mariosilva@gmail.com / 123456), adicionar dois itens de restaurantes diferentes, abrir o carrinho e finalizar.

> Ao finalizar, o app envia os itens para o serviço de pedidos. O servidor busca os preços e fretes no banco, grava o pedido e devolve o número e o total, que aparecem aqui embaixo.

**Tela:** terminal.

```bash
docker exec pedeja-banco mysql -uroot -padmin --default-character-set=utf8mb4 pedeja -e "SELECT * FROM pedidos"
```

> E aqui está o pedido gravado no MySQL.

## 6. Efeito da substituição (3:20–3:45)
**Ação:** `docker compose stop restaurantes`, puxar a lista para recarregar no app; depois `docker compose start restaurantes` e tocar em "Tentar novamente".

> Como os dados não estão mais no app, se eu parar o container de restaurantes a lista não carrega. Subindo o container de novo, os dados voltam.

## 7. Encerramento (3:45–4:00)
> Então, o PedeJá manteve o tema e o front-end da primeira avaliação, e agora todos os dados vêm de serviços web em containers Docker, com lazy-loading nas listas. Obrigado!
