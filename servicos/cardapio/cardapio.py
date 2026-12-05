import json
import os

import mysql.connector as mysql
from flask import Flask, Response

servico = Flask("cardapio")

DESCRICAO = "serviço de listagem dos itens do cardápio dos restaurantes do PedeJá"
VERSAO = "1.0"

SERVIDOR_BANCO = os.getenv("SERVIDOR_BANCO", "banco")
USUARIO_BANCO = os.getenv("USUARIO_BANCO", "root")
SENHA_BANCO = os.getenv("SENHA_BANCO", "admin")
NOME_BANCO = os.getenv("NOME_BANCO", "pedeja")


def get_conexao_bd():
    return mysql.connect(
        host=SERVIDOR_BANCO,
        user=USUARIO_BANCO,
        password=SENHA_BANCO,
        database=NOME_BANCO,
        charset="utf8mb4",
    )


def resposta_json(conteudo, status=200):
    return Response(json.dumps(conteudo, ensure_ascii=False), status=status, mimetype="application/json")


@servico.get("/")
def get_info():
    return resposta_json({"descricao": DESCRICAO, "versao": VERSAO})


# Lazy-loading: itens do restaurante com id maior que "ultimo_id",
# no máximo "tamanho_pagina" por requisição.
@servico.get("/<int:restaurante>/<int:ultimo_id>/<int:tamanho_pagina>")
def get_itens(restaurante, ultimo_id, tamanho_pagina):
    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        """
SELECT id, restaurante, nome, descricao, preco, IFNULL(imagem, '') AS imagem
FROM itens
WHERE restaurante = %s
AND id > %s
ORDER BY id ASC
LIMIT %s
        """,
        (restaurante, ultimo_id, min(tamanho_pagina, 50)),
    )
    itens = cursor.fetchall()
    for item in itens:
        item["preco"] = float(item["preco"])

    cursor.close()
    conexao.close()

    return resposta_json(itens)


if __name__ == "__main__":
    servico.run(host="0.0.0.0", debug=True)
