import psycopg2

# CONFIGURAÇÃO DE CONEXÃO
def conectar(usuario, senha):
    conn = psycopg2.connect(
        host="localhost",
        database="urna_eletronica",
        user=usuario,
        password=senha,
        port=5432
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

# CRUD CANDIDATOS [cite: 70]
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
    cur.execute("SELECT id_candidato, nome, partido FROM candidatos")
    candidatos = cur.fetchall()
    print("\n--- CANDIDATOS ---")
    for c in candidatos:
        print(f"ID: {c[0]} | Nome: {c[1]} | Partido: {c[2]}")

def excluir_candidato(conn):
    id_cand = input("ID do candidato a excluir: ")
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM candidatos WHERE id_candidato = %s", (id_cand,))
        conn.commit()
        print("Operação de exclusão concluída.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao excluir: {e}")

# CRUD ELEITORES [cite: 71]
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
    cur.execute("SELECT id_eleitor, nome, votou FROM eleitores")
    eleitores = cur.fetchall()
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
        print("Operação de exclusão concluída.")
    except Exception as e:
        conn.rollback()
        print(f"Erro ao excluir: {e}")

# REGISTRO DE VOTO [cite: 31, 72]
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

# APURAÇÃO [cite: 73]
def total_votos_candidato(conn):
    id_cand = input("ID do candidato: ")
    cur = conn.cursor()
    cur.execute("SELECT total_votos_candidato(%s)", (id_cand,))
    total = cur.fetchone()[0]
    print(f"Total de votos do candidato: {total}")

def vencedor_eleicao(conn):
    cur = conn.cursor()
    cur.execute("SELECT vencedor_eleicao()")
    resultado = cur.fetchone()[0]
    print(f"\n*** Vencedor da Eleição: {resultado} ***")

def percentual_votos(conn):
    id_cand = input("ID do candidato: ")
    cur = conn.cursor()
    cur.execute("SELECT percentual_votos(%s)", (id_cand,))
    resultado = cur.fetchone()[0]
    print(f"O candidato possui {resultado}% dos votos totais.")

# EXECUÇÃO PRINCIPAL [cite: 69]
def main():
    print("--- ACESSO AO SISTEMA ELEITORAL ---")
    usuario = input("Usuário: ")
    senha = input("Senha: ")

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