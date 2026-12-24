"""Gera clientes falsos (Faker, pt_BR) e grava na tabela clientes do PostgreSQL.

Versão do script usado na Aula 01 (exercício dos 100.000 clientes), com três diferenças:
  * a conexão vem de variáveis de ambiente (nenhuma senha fica no código);
  * as linhas são inseridas em lotes (execute_values), o que leva segundos em vez de minutos;
  * os comentários batem com o código (o original dizia "10000" e "50 caracteres").

Antes de rodar:
    pip install faker psycopg2-binary
    # Linux/macOS
    export PGHOST=localhost PGPORT=5432 PGDATABASE=aula_clientes_100k PGUSER=postgres
    export PGPASSWORD='...'            # a senha do seu usuário; não coloque no código nem no GitHub
    # Windows (PowerShell)
    $env:PGHOST="localhost"; $env:PGDATABASE="aula_clientes_100k"; $env:PGUSER="postgres"; $env:PGPASSWORD="..."

A tabela clientes precisa existir (veja ../sql/02-exercicio-clientes-100k.sql, a parte "Item 1"):
    id serial PK, nome varchar(100), cidade varchar(100), telefone varchar(15), email varchar(100)

Uso:
    python gerar_clientes_fake.py            # 100.000 registros
    python gerar_clientes_fake.py 5000       # outra quantidade
"""
import os
import sys

import psycopg2
from faker import Faker
from psycopg2.extras import execute_values

TOTAL = int(sys.argv[1]) if len(sys.argv) > 1 else 100_000
LOTE = 5_000

fake = Faker("pt_BR")

# host, porta, banco, usuário e senha são lidos das variáveis PGHOST, PGPORT, PGDATABASE,
# PGUSER e PGPASSWORD pelo próprio psycopg2/libpq; aqui só damos valores padrão não sensíveis.
conn = psycopg2.connect(
    host=os.environ.get("PGHOST", "localhost"),
    port=os.environ.get("PGPORT", "5432"),
    dbname=os.environ.get("PGDATABASE", "aula_clientes_100k"),
    user=os.environ.get("PGUSER", "postgres"),
    # sem password=...: o psycopg2 usa PGPASSWORD (ou ~/.pgpass) automaticamente
)
cursor = conn.cursor()

inseridos = 0
while inseridos < TOTAL:
    quantidade = min(LOTE, TOTAL - inseridos)
    linhas = [
        (
            fake.name()[:100],          # nome (até 100 caracteres)
            fake.city()[:100],          # cidade (até 100 caracteres)
            fake.phone_number()[:15],   # telefone (até 15 caracteres)
            fake.email()[:100],         # email (até 100 caracteres)
        )
        for _ in range(quantidade)
    ]
    execute_values(
        cursor,
        "INSERT INTO clientes (nome, cidade, telefone, email) VALUES %s",
        linhas,
    )
    conn.commit()
    inseridos += quantidade
    print(f"Inseridos {inseridos}/{TOTAL}")

cursor.close()
conn.close()
print("Registros inseridos com sucesso!")
