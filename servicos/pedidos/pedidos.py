import json
import os

import mysql.connector as mysql
from flask import Flask, Response, request

servico = Flask("pedidos")

DESCRICAO = "serviço de registro dos pedidos do PedeJá"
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


# Recebe {"email": ..., "endereco": ..., "itens": [id, id, ...]}.
# Preços e fretes são lidos do banco, não do app; o frete é cobrado
# uma vez por restaurante presente no pedido.
@servico.post("/")
def criar_pedido():
    dados = request.get_json(silent=True) or {}
    email = dados.get("email")
    endereco = dados.get("endereco")
    ids = dados.get("itens")

    if not email or not endereco or not isinstance(ids, list) or not ids:
        return resposta_json({"erro": "pedido inválido"}, 400)
    if not all(isinstance(i, int) for i in ids):
        return resposta_json({"erro": "itens inválidos"}, 400)

    conexao = get_conexao_bd()
    cursor = conexao.cursor(dictionary=True)
    try:
        marcadores = ", ".join(["%s"] * len(set(ids)))
        cursor.execute(
            f"""
SELECT itens.id, itens.preco, restaurantes.id AS restaurante, restaurantes.frete
FROM itens, restaurantes
WHERE restaurantes.id = itens.restaurante
AND itens.id IN ({marcadores})
            """,
            tuple(set(ids)),
        )
        encontrados = {i["id"]: i for i in cursor.fetchall()}
        if len(encontrados) != len(set(ids)):
            return resposta_json({"erro": "item não encontrado"}, 400)

        subtotal = sum(encontrados[i]["preco"] for i in ids)
        fretes = {encontrados[i]["restaurante"]: encontrados[i]["frete"] for i in ids}
        frete = sum(fretes.values())
        total = subtotal + frete

        cursor.execute(
            """
INSERT INTO pedidos (email, endereco, subtotal, frete, total, data)
VALUES (%s, %s, %s, %s, %s, NOW())
            """,
            (email, endereco, subtotal, frete, total),
        )
        pedido = cursor.lastrowid
        cursor.executemany(
            "INSERT INTO pedido_itens (pedido, item, preco) VALUES (%s, %s, %s)",
            [(pedido, i, encontrados[i]["preco"]) for i in ids],
        )
        conexao.commit()
    except Exception as e:
        conexao.rollback()
        servico.logger.error(e)
        return resposta_json({"erro": "erro ao registrar o pedido"}, 500)
    finally:
        cursor.close()
        conexao.close()

    return resposta_json(
        {"id": pedido, "subtotal": float(subtotal), "frete": float(frete), "total": float(total)},
        201,
    )


if __name__ == "__main__":
    servico.run(host="0.0.0.0", debug=True)
