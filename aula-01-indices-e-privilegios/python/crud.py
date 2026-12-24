"""CRUD de clientes (menu no terminal) para praticar privilégios.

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
Cada opção do menu usa um comando diferente (INSERT, SELECT, UPDATE, DELETE): vá retirando e
dando permissões ao usuário dante e veja qual opção passa a falhar.
"""

import os

import psycopg2
from psycopg2 import sql

# Configuração do banco de dados
DB_CONFIG = {
  'host': os.environ.get('PGHOST', 'localhost'),
  'database': os.environ.get('PGDATABASE', 'bd2_aula2'),
  'user': os.environ.get('PGUSER', 'dante'),
  'password': os.environ['PGPASSWORD'],   # variável de ambiente; não escreva a senha aqui
  'port': int(os.environ.get('PGPORT', '5432'))
}

def conectar():
  return psycopg2.connect(**DB_CONFIG)

def criar_tabela():
  conn = conectar()
  cursor = conn.cursor()
  cursor.execute('''
    CREATE TABLE IF NOT EXISTS clientes (
      id SERIAL PRIMARY KEY,
      nome VARCHAR(100) NOT NULL,
      telefone VARCHAR(15) NOT NULL
    )
  ''')
  conn.commit()
  cursor.close()
  conn.close()
  print("Tabela criada com sucesso!")

def criar_cliente(nome, telefone):
  conn = conectar()
  cursor = conn.cursor()
  cursor.execute('INSERT INTO clientes (nome, telefone) VALUES (%s, %s)', (nome, telefone))
  conn.commit()
  cursor.close()
  conn.close()
  print("Cliente criado com sucesso!")

def listar_clientes():
  conn = conectar()
  cursor = conn.cursor()
  cursor.execute('SELECT * FROM clientes')
  clientes = cursor.fetchall()
  cursor.close()
  conn.close()
  
  if clientes:
    for cliente in clientes:
      print(f"ID: {cliente[0]}, Nome: {cliente[1]}, Telefone: {cliente[2]}")
  else:
    print("Nenhum cliente cadastrado!")

def atualizar_cliente(id, nome, telefone):
  conn = conectar()
  cursor = conn.cursor()
  cursor.execute('UPDATE clientes SET nome = %s, telefone = %s WHERE id = %s', (nome, telefone, id))
  conn.commit()
  cursor.close()
  conn.close()
  print("Cliente atualizado com sucesso!")

def deletar_cliente(id):
  conn = conectar()
  cursor = conn.cursor()
  cursor.execute('DELETE FROM clientes WHERE id = %s', (id,))
  conn.commit()
  cursor.close()
  conn.close()
  print("Cliente deletado com sucesso!")

def menu():
  
  while True:
    print("\n=== MENU CRUD CLIENTES ===")
    print("1. Criar cliente")
    print("2. Listar clientes")
    print("3. Atualizar cliente")
    print("4. Deletar cliente")
    print("5. Sair")
    
    opcao = input("Escolha uma opção: ")
    
    if opcao == '1':
      nome = input("Nome: ")
      telefone = input("Telefone: ")
      criar_cliente(nome, telefone)
    elif opcao == '2':
      listar_clientes()
    elif opcao == '3':
      listar_clientes()
      id = int(input("ID do cliente a atualizar: "))
      nome = input("Novo nome: ")
      telefone = input("Novo telefone: ")
      atualizar_cliente(id, nome, telefone)
    elif opcao == '4':
      listar_clientes()
      id = int(input("ID do cliente a deletar: "))
      deletar_cliente(id)
    elif opcao == '5':
      print("Saindo...")
      break
    else:
      print("Opção inválida!")

if __name__ == '__main__':
  menu()