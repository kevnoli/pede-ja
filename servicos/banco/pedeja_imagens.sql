-- Imagens do catálogo de demonstração. Execute depois de pedeja.sql.
-- Também pode ser executado em um banco já inicializado.

SET NAMES utf8mb4;
USE pedeja;

START TRANSACTION;

UPDATE restaurantes SET logo = 'restaurante_4.png' WHERE id = 4 AND nome = 'Tempero Baiano' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_5.png' WHERE id = 5 AND nome = 'Lanchonete Central' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_6.png' WHERE id = 6 AND nome = 'Sushi da Serra' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_7.png' WHERE id = 7 AND nome = 'Doce Encanto' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_8.png' WHERE id = 8 AND nome = 'Churrascaria Conquista' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_9.png' WHERE id = 9 AND nome = 'Cuscuz & Cia' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_10.png' WHERE id = 10 AND nome = 'Pastelaria do Mercado' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_11.png' WHERE id = 11 AND nome = 'Verde Vida Saladas' AND (logo IS NULL OR logo = '');
UPDATE restaurantes SET logo = 'restaurante_12.png' WHERE id = 12 AND nome = 'Açaí da Esquina' AND (logo IS NULL OR logo = '');

UPDATE itens SET imagem = 'moqueca_de_peixe.jpg' WHERE id = 10 AND nome = 'Moqueca de peixe' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'bobo_de_camarao.jpg' WHERE id = 11 AND nome = 'Bobó de camarão' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'xinxim_de_galinha.jpg' WHERE id = 12 AND nome = 'Xinxim de galinha' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'arroz_de_hauca.jpg' WHERE id = 13 AND nome = 'Arroz de hauçá' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'vatapa.jpg' WHERE id = 14 AND nome = 'Vatapá' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'caruru.jpg' WHERE id = 15 AND nome = 'Caruru' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'feijoada_baiana.jpg' WHERE id = 16 AND nome = 'Feijoada baiana' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'cocada_de_forno.jpg' WHERE id = 17 AND nome = 'Cocada de forno' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'x_tudo.jpg' WHERE id = 18 AND nome = 'X-tudo' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'misto_quente.jpg' WHERE id = 19 AND nome = 'Misto quente' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'coxinha.jpg' WHERE id = 20 AND nome = 'Coxinha' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'pao_de_queijo.jpg' WHERE id = 21 AND nome = 'Pão de queijo' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'suco_de_laranja.jpg' WHERE id = 22 AND nome = 'Suco de laranja' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'vitamina_de_banana.jpg' WHERE id = 23 AND nome = 'Vitamina de banana' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'combinado_sushi.jpg' WHERE id = 24 AND nome = 'Combinado 20 peças' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'temaki_de_salmao.jpg' WHERE id = 25 AND nome = 'Temaki de salmão' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'hot_roll.jpg' WHERE id = 26 AND nome = 'Hot roll' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'yakisoba.jpg' WHERE id = 27 AND nome = 'Yakisoba' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'missoshiru.jpg' WHERE id = 28 AND nome = 'Missoshiru' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'bolo_de_chocolate.jpg' WHERE id = 29 AND nome = 'Bolo de chocolate' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'torta_de_limao.jpg' WHERE id = 30 AND nome = 'Torta de limão' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'brigadeiros.jpg' WHERE id = 31 AND nome = 'Brigadeiros' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'pudim.jpg' WHERE id = 32 AND nome = 'Pudim' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'quindim.jpg' WHERE id = 33 AND nome = 'Quindim' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'picanha_na_chapa.jpg' WHERE id = 34 AND nome = 'Picanha na chapa' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'costela_assada.jpg' WHERE id = 35 AND nome = 'Costela assada' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'frango_na_brasa.jpg' WHERE id = 36 AND nome = 'Frango na brasa' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'linguica_toscana.jpg' WHERE id = 37 AND nome = 'Linguiça toscana' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'cuscuz_com_ovo.jpg' WHERE id = 38 AND nome = 'Cuscuz com ovo' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'cuscuz_com_carne_de_sol.jpg' WHERE id = 39 AND nome = 'Cuscuz com carne de sol' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'tapioca_de_coco.jpg' WHERE id = 40 AND nome = 'Tapioca de coco' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'cafe_com_leite.jpg' WHERE id = 41 AND nome = 'Café com leite' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'pastel_de_carne.jpg' WHERE id = 42 AND nome = 'Pastel de carne' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'pastel_de_queijo.jpg' WHERE id = 43 AND nome = 'Pastel de queijo' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'pastel_de_palmito.jpg' WHERE id = 44 AND nome = 'Pastel de palmito' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'caldo_de_cana.jpg' WHERE id = 45 AND nome = 'Caldo de cana' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'salada_caesar.jpg' WHERE id = 46 AND nome = 'Salada Caesar' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'bowl_de_quinoa.jpg' WHERE id = 47 AND nome = 'Bowl de quinoa' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'wrap_de_frango.jpg' WHERE id = 48 AND nome = 'Wrap de frango' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'suco_verde.jpg' WHERE id = 49 AND nome = 'Suco verde' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'acai_banana_granola.jpg' WHERE id = 50 AND nome = 'Açaí 500 ml' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'acai_morango_granola.jpg' WHERE id = 51 AND nome = 'Açaí 300 ml' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'cupuacu.jpg' WHERE id = 52 AND nome = 'Cupuaçu 500 ml' AND (imagem IS NULL OR imagem = '');
UPDATE itens SET imagem = 'milk_shake_de_acai.jpg' WHERE id = 53 AND nome = 'Milk-shake de açaí' AND (imagem IS NULL OR imagem = '');

COMMIT;
