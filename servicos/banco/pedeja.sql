-- Banco de dados do PedeJá.
-- Executado automaticamente pelo container "banco" na primeira inicialização
-- (pasta /docker-entrypoint-initdb.d da imagem oficial do MySQL).

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS pedeja CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE pedeja;

CREATE TABLE restaurantes (
  id INT NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  frete DECIMAL(8, 2) NOT NULL,
  logo VARCHAR(255) NULL,
  PRIMARY KEY (id)
);

CREATE TABLE itens (
  id INT NOT NULL AUTO_INCREMENT,
  restaurante INT NOT NULL,
  nome VARCHAR(120) NOT NULL,
  descricao VARCHAR(255) NOT NULL,
  preco DECIMAL(8, 2) NOT NULL,
  imagem VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_itens_restaurantes FOREIGN KEY (restaurante) REFERENCES restaurantes (id)
);

CREATE TABLE pedidos (
  id INT NOT NULL AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL,
  endereco VARCHAR(255) NOT NULL,
  subtotal DECIMAL(10, 2) NOT NULL,
  frete DECIMAL(10, 2) NOT NULL,
  total DECIMAL(10, 2) NOT NULL,
  data DATETIME NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE pedido_itens (
  id INT NOT NULL AUTO_INCREMENT,
  pedido INT NOT NULL,
  item INT NOT NULL,
  preco DECIMAL(8, 2) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_pedido_itens_pedidos FOREIGN KEY (pedido) REFERENCES pedidos (id),
  CONSTRAINT fk_pedido_itens_itens FOREIGN KEY (item) REFERENCES itens (id)
);

-- Os três primeiros restaurantes são os mesmos da Avaliação I (antigo restaurantes.json).
-- Os demais foram incluídos para que a paginação (lazy-loading) fique visível.
INSERT INTO restaurantes (id, nome, frete, logo) VALUES
  (1, 'Cantina da Praça', 5.00, 'restaurante_1.png'),
  (2, 'Forno da Vila', 7.50, 'restaurante_2.png'),
  (3, 'Sabor do Acarajé', 4.00, 'restaurante_3.png'),
  (4, 'Tempero Baiano', 6.00, NULL),
  (5, 'Lanchonete Central', 3.50, NULL),
  (6, 'Sushi da Serra', 9.00, NULL),
  (7, 'Doce Encanto', 4.50, NULL),
  (8, 'Churrascaria Conquista', 8.00, NULL),
  (9, 'Cuscuz & Cia', 3.00, NULL),
  (10, 'Pastelaria do Mercado', 3.50, NULL),
  (11, 'Verde Vida Saladas', 5.50, NULL),
  (12, 'Açaí da Esquina', 4.00, NULL);

INSERT INTO itens (restaurante, nome, descricao, preco, imagem) VALUES
  (1, 'Prato feito', 'Arroz, feijão, frango grelhado e salada.', 22.00, 'prato_feito.jpg'),
  (1, 'Lasanha', 'Massa com molho de tomate, carne e queijo.', 28.50, 'lasanha.jpg'),
  (1, 'Suco de acerola', 'Suco natural de acerola, copo de 300 ml.', 7.00, 'suco_acerola.jpg'),
  (2, 'Pizza de muçarela', 'Molho de tomate, muçarela e orégano. Oito fatias.', 42.00, 'pizza_mucarela.jpg'),
  (2, 'Pizza de calabresa', 'Molho de tomate, calabresa e cebola. Oito fatias.', 46.00, 'pizza_calabresa.jpg'),
  (2, 'Pão de alho', 'Pão assado com manteiga de alho.', 9.00, 'pao_alho.jpg'),
  (3, 'Acarajé completo', 'Bolinho de feijão-fradinho com vatapá, caruru e camarão.', 18.00, 'acaraje.jpg'),
  (3, 'Abará', 'Massa de feijão-fradinho cozida na folha de bananeira com vatapá.', 15.00, 'abara.jpg'),
  (3, 'Cocada', 'Doce de coco preparado artesanalmente.', 5.50, 'cocada.jpg'),
  (4, 'Moqueca de peixe', 'Peixe no dendê com leite de coco, arroz e pirão.', 54.00, NULL),
  (4, 'Bobó de camarão', 'Creme de aipim com camarão e dendê.', 49.00, NULL),
  (4, 'Xinxim de galinha', 'Frango com amendoim, castanha e camarão seco.', 38.00, NULL),
  (4, 'Arroz de hauçá', 'Arroz com carne de sol desfiada e camarão.', 36.00, NULL),
  (4, 'Vatapá', 'Porção de vatapá com pão.', 19.00, NULL),
  (4, 'Caruru', 'Quiabo com camarão seco e dendê.', 17.00, NULL),
  (4, 'Feijoada baiana', 'Feijão-mulatinho com carnes, arroz e farofa.', 42.00, NULL),
  (4, 'Cocada de forno', 'Cocada assada com leite condensado.', 8.00, NULL),
  (5, 'X-tudo', 'Hambúrguer, ovo, presunto, queijo, bacon e salada.', 24.00, NULL),
  (5, 'Misto quente', 'Pão de forma com presunto e queijo.', 9.00, NULL),
  (5, 'Coxinha', 'Coxinha de frango com catupiry.', 7.00, NULL),
  (5, 'Pão de queijo', 'Porção com seis unidades.', 10.00, NULL),
  (5, 'Suco de laranja', 'Suco natural, copo de 400 ml.', 8.00, NULL),
  (5, 'Vitamina de banana', 'Banana, leite e aveia.', 9.50, NULL),
  (6, 'Combinado 20 peças', 'Sashimi, niguiri e uramaki variados.', 69.00, NULL),
  (6, 'Temaki de salmão', 'Cone de alga com arroz, salmão e cebolinha.', 29.00, NULL),
  (6, 'Hot roll', 'Oito peças empanadas com salmão e cream cheese.', 32.00, NULL),
  (6, 'Yakisoba', 'Macarrão oriental com legumes e carne.', 38.00, NULL),
  (6, 'Missoshiru', 'Sopa de missô com tofu e cebolinha.', 12.00, NULL),
  (7, 'Bolo de chocolate', 'Fatia com cobertura de brigadeiro.', 12.00, NULL),
  (7, 'Torta de limão', 'Fatia com merengue maçaricado.', 13.00, NULL),
  (7, 'Brigadeiros', 'Caixa com seis unidades.', 15.00, NULL),
  (7, 'Pudim', 'Pudim de leite condensado, fatia.', 9.00, NULL),
  (7, 'Quindim', 'Doce de gema e coco.', 7.50, NULL),
  (8, 'Picanha na chapa', 'Picanha com arroz, farofa e vinagrete. Serve duas pessoas.', 89.00, NULL),
  (8, 'Costela assada', 'Costela bovina assada lentamente, com mandioca.', 72.00, NULL),
  (8, 'Frango na brasa', 'Meio frango com batata frita.', 39.00, NULL),
  (8, 'Linguiça toscana', 'Porção com pão de alho.', 28.00, NULL),
  (9, 'Cuscuz com ovo', 'Cuscuz de milho com ovo e manteiga.', 12.00, NULL),
  (9, 'Cuscuz com carne de sol', 'Cuscuz de milho com carne de sol acebolada.', 22.00, NULL),
  (9, 'Tapioca de coco', 'Tapioca com coco e leite condensado.', 10.00, NULL),
  (9, 'Café com leite', 'Copo de 300 ml.', 5.00, NULL),
  (10, 'Pastel de carne', 'Pastel grande de carne moída.', 9.00, NULL),
  (10, 'Pastel de queijo', 'Pastel grande de muçarela.', 9.00, NULL),
  (10, 'Pastel de palmito', 'Pastel grande de palmito.', 10.00, NULL),
  (10, 'Caldo de cana', 'Copo de 500 ml.', 7.00, NULL),
  (11, 'Salada Caesar', 'Alface, frango grelhado, croutons e parmesão.', 27.00, NULL),
  (11, 'Bowl de quinoa', 'Quinoa, grão-de-bico, legumes assados e tahine.', 31.00, NULL),
  (11, 'Wrap de frango', 'Tortilha integral com frango e folhas.', 23.00, NULL),
  (11, 'Suco verde', 'Couve, limão, maçã e gengibre.', 10.00, NULL),
  (12, 'Açaí 500 ml', 'Com banana, granola e leite em pó.', 18.00, NULL),
  (12, 'Açaí 300 ml', 'Com morango e granola.', 13.00, NULL),
  (12, 'Cupuaçu 500 ml', 'Creme de cupuaçu com granola.', 19.00, NULL),
  (12, 'Milk-shake de açaí', 'Copo de 400 ml.', 16.00, NULL);
