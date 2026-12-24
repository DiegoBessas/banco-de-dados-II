"""Cadastro de cliente pela linha de comando (INSERT na tabela clientes).

Versão publicada do arquivo feito na prática de privilégios (Aula 01). A única mudança em relação ao
original é a conexão: host, banco, usuário e senha vêm de variáveis de ambiente, para que nenhuma
senha fique no código nem vá para o GitHub.

Antes de rodar:  pip install psycopg2-binary
    # Linux/macOS
    export PGHOST=localhost PGPORT=5432 PGDATABASE=bd2_aula2 PGUSER=dante
    export PGPASSWORD='...'     # a senha que você definiu no CREATE USER dante
    # Windows (PowerShell)
    $env:PGDATABASE="bd2_aula2"; $env:PGUSER="dante"; $env:PGPASSWORD="..."

O banco e o usuário são criados por ../sql/07-pratica-privilegios-python.sql.
O usuário dante só pode o que o GRANT permitir: sem INSERT, o cadastro falha com permission denied.
"""

import os

import psycopg2

def conectar_banco():
  try:
    conexao = psycopg2.connect(
      host=os.environ.get("PGHOST", "localhost"),
      database=os.environ.get("PGDATABASE", "bd2_aula2"),
      user=os.environ.get("PGUSER", "dante"),
      password=os.environ["PGPASSWORD"],   # variável de ambiente; não escreva a senha aqui
      port=os.environ.get("PGPORT", "5432")
    )
    return conexao
  except psycopg2.Error as e:
    print(f"Erro ao conectar: {e}")
    return None

def inserir_cliente(nome, telefone):
  conexao = conectar_banco()
  if conexao is None:
    return
  
  try:
    cursor = conexao.cursor()
    query = "INSERT INTO clientes (nome, telefone) VALUES (%s, %s)"
    cursor.execute(query, (nome, telefone))
    conexao.commit()
    print("Cliente inserido com sucesso!")
  except psycopg2.Error as e:
    print(f"Erro ao inserir: {e}")
  finally:
    cursor.close()
    conexao.close()

if __name__ == "__main__":
  nome = input("Digite o nome: ")
  telefone = input("Digite o telefone: ")
  inserir_cliente(nome, telefone)