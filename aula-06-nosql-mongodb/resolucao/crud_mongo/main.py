from banco import alunos


# CORREÇÃO: int(input(...)) derrubava o programa com ValueError se o usuário digitasse letras na idade
def ler_inteiro(texto):
    while True:
        try:
            return int(input(texto))
        except ValueError:
            print("Digite um número inteiro.")


def inserir():
    print("\n=== CADASTRAR ALUNO ===")

    nome = input("Nome: ")
    idade = ler_inteiro("Idade: ")
    curso = input("Curso: ")

    aluno = {
        "nome": nome,
        "idade": idade,
        "curso": curso
    }

    resultado = alunos.insert_one(aluno)

    print("\nAluno cadastrado.")
    print("ID:", resultado.inserted_id)


def listar():

    print("\n=== LISTA DE ALUNOS ===")

    registros = alunos.find()

    encontrou = False

    for aluno in registros:

        encontrou = True

        print("---------------------")
        print("ID:", aluno["_id"])
        print("Nome:", aluno["nome"])
        print("Idade:", aluno["idade"])
        print("Curso:", aluno["curso"])

    if not encontrou:
        print("Nenhum aluno encontrado.")


def buscar():

    print("\n=== BUSCAR ALUNO ===")

    nome = input("Digite o nome: ")

    resultado = alunos.find({
        "nome": nome
    })

    encontrou = False

    for aluno in resultado:

        encontrou = True

        print("---------------------")
        print("Nome:", aluno["nome"])
        print("Idade:", aluno["idade"])
        print("Curso:", aluno["curso"])

    if not encontrou:
        print("Aluno não encontrado.")


def atualizar():

    print("\n=== ATUALIZAR ALUNO ===")

    nome = input("Aluno a alterar: ")

    novo_curso = input("Novo curso: ")

    resultado = alunos.update_one(
        {"nome": nome},
        {
            "$set": {
                "curso": novo_curso
            }
        }
    )

    # CORREÇÃO: modified_count é 0 também quando o aluno EXISTE mas já está no curso informado (nada muda).
    # matched_count diz se o filtro encontrou o aluno; modified_count, se algo foi de fato alterado.
    if resultado.modified_count:
        print("Atualizado com sucesso.")
    elif resultado.matched_count:
        print("O aluno já estava neste curso; nada foi alterado.")
    else:
        print("Aluno não encontrado.")


def excluir():

    print("\n=== EXCLUIR ALUNO ===")

    nome = input("Nome do aluno: ")

    resultado = alunos.delete_one({
        "nome": nome
    })

    if resultado.deleted_count:
        print("Aluno removido.")
    else:
        print("Aluno não encontrado.")


def menu():

    while True:

        print("\n===== CRUD MONGODB =====")
        print("1 - Inserir")
        print("2 - Listar")
        print("3 - Buscar")
        print("4 - Atualizar")
        print("5 - Excluir")
        print("0 - Sair")

        opcao = input("\nOpção: ")

        if opcao == "1":
            inserir()

        elif opcao == "2":
            listar()

        elif opcao == "3":
            buscar()

        elif opcao == "4":
            atualizar()

        elif opcao == "5":
            excluir()

        elif opcao == "0":
            break

        else:
            print("Opção inválida.")


# CORREÇÃO: sem esta guarda, o menu abria só de importar o arquivo (impede reaproveitar as funções e testar)
if __name__ == "__main__":
    menu()