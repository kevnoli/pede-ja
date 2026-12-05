import json
import os

import mysql.connector as mysql
from flask import Flask, Response

servico = Flask("restaurantes")

DESCRICAO = "serviço de listagem de restaurantes do PedeJá"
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


def formatar(restaurante):
    restaurante["frete"] = float(restaurante["frete"])
    return restaurante


@servico.get("/")
def get_info():
    return resposta_json({"descricao": DESCRICAO, "versao": VERSAO})


# Lazy-loading: devolve no máximo "tamanho_pagina" restaurantes cujo id é maior
# que "ultimo_id" (paginação por cursor). O app envia o id do último restaurante
# recebido para buscar a próxima página.
@servico.get("/<int:ultimo_id>/<int:tamanho_pagina>")
def get_restaurantes(ultimo_id, tamanho_pagina):
    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        """
SELECT id, nome, frete, IFNULL(logo, '') AS logo
FROM restaurantes
WHERE id > %s
ORDER BY id ASC
LIMIT %s
        """,
        (ultimo_id, min(tamanho_pagina, 50)),
    )
    restaurantes = [formatar(r) for r in cursor.fetchall()]

    cursor.close()
    conexao.close()

    return resposta_json(restaurantes)


@servico.get("/<int:id>")
def get_restaurante(id):
    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    cursor.execute(
        "SELECT id, nome, frete, IFNULL(logo, '') AS logo FROM restaurantes WHERE id = %s",
        (id,),
    )
    restaurante = cursor.fetchone()

    cursor.close()
    conexao.close()

    if restaurante is None:
        return resposta_json({"erro": "restaurante não encontrado"}, 404)
    return resposta_json(formatar(restaurante))


if __name__ == "__main__":
    servico.run(host="0.0.0.0", debug=True)
