"""Sistema da urna eletrônica (Parte 6 da atividade): menu no terminal sobre o banco urna_eletronica.

Mesmas opções do arquivo feito na aula (../resolucao-original/urna_eletronica.py). Mudanças:
  * a senha é digitada com getpass (não aparece na tela);
  * host, porta e banco podem vir de variáveis de ambiente (PGHOST, PGPORT, PGDATABASE);
  * as consultas de leitura e de apuração tratam erros (por exemplo "permission denied" quando o
    usuário não tem acesso), em vez de encerrar o programa com um traceback;
  * a exclusão avisa quando o ID não existe;
  * removidos os "[cite: nn]" que sobraram de um texto colado nos comentários.

Antes de rodar:  pip install psycopg2-binary
Usuários do laboratório (criados em ../sql/04-usuarios-e-privilegios.sql): mesario, analista e administrador.
"""
import os
from getpass import getpass

import psycopg2

# CONFIGURAÇÃO DE CONEXÃO
def conectar(usuario, senha):
    conn = psycopg2.connect(
        host=os.environ.get("PGHOST", "localhost"),
        database=os.environ.get("PGDATABASE", "urna_eletronica"),
        user=usuario,
        password=senha,
        port=os.environ.get("PGPORT", "5432")
    )
    return conn

# INTERFACE
def menu():
    print("\n==== URNA ELETRÔNICA ====")
    print("1 - Cadastrar candidato")
    print("2 - Listar candidatos")
    print("3 - Excluir candidato")
    print("4 - Cadastrar eleitor")
    print("5 - Listar eleitores")
    print("6 - Excluir eleitor")
    print("7 - Registrar voto")
    print("8 - Total de votos do candidato")
    print("9 - Vencedor da eleição")
    print("10 - Percentual de votos")
    print("0 - Sair")

# CRUD CANDIDATOS
def cadastrar_candidato(conn):
    nome = input("Nome do candidato: ")
    partido = input("Partido: ")
    curso = input("Curso: ")
    cur = conn.cursor()
    try:
        cur.execute(
            "INSERT INTO candidatos(nome, partido, curso) VALUES (%s,%s,%s)",
            (nome, partido, curso)
        )
        conn.commit()
        print("Candidato cadastrado com sucesso.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao cadastrar: {e}")

def listar_candidatos(conn):
    cur = conn.cursor()
    try:
        cur.execute("SELECT id_candidato, nome, partido FROM candidatos ORDER BY id_candidato")
        candidatos = cur.fetchall()
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Erro ao listar: {e}")
        return
    print("\n--- CANDIDATOS ---")
    for c in candidatos:
        print(f"ID: {c[0]} | Nome: {c[1]} | Partido: {c[2]}")

def excluir_candidato(conn):
    id_cand = input("ID do candidato a excluir: ")
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM candidatos WHERE id_candidato = %s", (id_cand,))
        conn.commit()
        print("Candidato excluído." if cur.rowcount else "Nenhum candidato com esse ID.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao excluir: {e}")

# CRUD ELEITORES
def cadastrar_eleitor(conn):
    nome = input("Nome do eleitor: ")
    curso = input("Curso: ")
    cur = conn.cursor()
    try:
        cur.execute(
            "INSERT INTO eleitores(nome, curso) VALUES (%s,%s)",
            (nome, curso)
        )
        conn.commit()
        print("Eleitor cadastrado com sucesso.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao cadastrar: {e}")

def listar_eleitores(conn):
    cur = conn.cursor()
    try:
        cur.execute("SELECT id_eleitor, nome, votou FROM eleitores ORDER BY id_eleitor")
        eleitores = cur.fetchall()
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Erro ao listar: {e}")
        return
    print("\n--- ELEITORES ---")
    for e in eleitores:
        status = "SIM" if e[2] else "NÃO"
        print(f"ID: {e[0]} | Nome: {e[1]} | Já votou: {status}")

def excluir_eleitor(conn):
    id_elei = input("ID do eleitor a excluir: ")
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM eleitores WHERE id_eleitor = %s", (id_elei,))
        conn.commit()
        print("Eleitor excluído." if cur.rowcount else "Nenhum eleitor com esse ID.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao excluir: {e}")

# REGISTRO DE VOTO
def registrar_voto(conn):
    eleitor = input("ID do eleitor: ")
    candidato = input("ID do candidato: ")
    cur = conn.cursor()
    try:
        cur.execute("SELECT registrar_voto(%s, %s)", (eleitor, candidato))
        resultado = cur.fetchone()[0]
        conn.commit()
        print(f"\nResultado: {resultado}")
    except Exception as e:
        conn.rollback()
        print(f"Erro no processo de votação: {e}")

# APURAÇÃO
def total_votos_candidato(conn):
    id_cand = input("ID do candidato: ")
    cur = conn.cursor()
    try:
        cur.execute("SELECT total_votos_candidato(%s)", (id_cand,))
        total = cur.fetchone()[0]
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Erro na apuração: {e}")
        return
    print(f"Total de votos do candidato: {total}")

def vencedor_eleicao(conn):
    cur = conn.cursor()
    try:
        cur.execute("SELECT vencedor_eleicao()")
        resultado = cur.fetchone()[0]
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Erro na apuração: {e}")
        return
    print(f"\n*** Vencedor da Eleição: {resultado} ***")

def percentual_votos(conn):
    id_cand = input("ID do candidato: ")
    cur = conn.cursor()
    try:
        cur.execute("SELECT percentual_votos(%s)", (id_cand,))
        resultado = cur.fetchone()[0]
        conn.commit()
    except Exception as e:
        conn.rollback()
        print(f"Erro na apuração: {e}")
        return
    print(f"O candidato possui {resultado}% dos votos totais.")

# EXECUÇÃO PRINCIPAL
def main():
    print("--- ACESSO AO SISTEMA ELEITORAL ---")
    usuario = input("Usuário: ")
    senha = getpass("Senha: ")

    try:
        conn = conectar(usuario, senha)
        print("Conexão estabelecida com sucesso!")
    except Exception as e:
        print(f"Falha na autenticação: {e}")
        return

    while True:
        menu()
        opcao = input("Escolha uma opção: ")

        if opcao == "1": cadastrar_candidato(conn)
        elif opcao == "2": listar_candidatos(conn)
        elif opcao == "3": excluir_candidato(conn)
        elif opcao == "4": cadastrar_eleitor(conn)
        elif opcao == "5": listar_eleitores(conn)
        elif opcao == "6": excluir_eleitor(conn)
        elif opcao == "7": registrar_voto(conn)
        elif opcao == "8": total_votos_candidato(conn)
        elif opcao == "9": vencedor_eleicao(conn)
        elif opcao == "10": percentual_votos(conn)
        elif opcao == "0":
            print("Encerrando sistema...")
            break
        else:
            print("Opção inválida.")

    conn.close()

if __name__ == "__main__":
    main()