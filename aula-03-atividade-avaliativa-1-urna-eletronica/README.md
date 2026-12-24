# Aula 03 — Atividade avaliativa 1: urna eletrônica

Terceira aula da disciplina de **Banco de Dados II**, dedicada a uma **atividade avaliativa** que reúne tudo o que foi visto até aqui (modelagem, SQL, funções em PL/pgSQL, índices e privilégios) em um único projeto: o banco de dados de uma **urna eletrônica** para a eleição de um representante estudantil. O sistema cadastra eleitores e candidatos, registra votos **somente por uma função** (nunca por `INSERT` direto), faz a apuração, protege o acesso com três perfis de usuário e tem um programa em Python que usa tudo isso.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | PostgreSQL (testado na versão 16.15) |
| Ferramentas | pgAdmin ou psql; Python com psycopg2 |
| Material de origem | Enunciado (3 páginas), script SQL único feito na aula (6 partes) e o sistema em Python (`urna_eletronica.py`) |

## Conteúdo desta pasta

```
aula-03-atividade-avaliativa-1-urna-eletronica/
├── README.md
├── material/
│   └── enunciado-urna-eletronica.pdf              # enunciado da atividade (original, sem alterações)
├── resolucao/                                     # arquivo feito na aula, já corrigido
│   └── atividade_urna_eletronica_postgresql.sql   # partes 1 a 5 em um único arquivo
├── resolucao-original/                            # os arquivos como foram feitos na aula, sem alterações
│   ├── atividade_urna_eletronica_postgresql.sql
│   └── urna_eletronica.py
├── python/
│   └── urna_eletronica.py                         # sistema da parte 6, com senha digitada em getpass
└── sql/                                           # a mesma resolução dividida por parte, com testes
    ├── 00-criar-banco.sql                         # cria o banco urna_eletronica
    ├── 01-tabelas.sql                             # parte 1: eleitores, candidatos e votos
    ├── 02-funcoes.sql                             # partes 2 e 3: registrar_voto e funções de apuração
    ├── 03-indices.sql                             # parte 4: índices e EXPLAIN
    ├── 04-usuarios-e-privilegios.sql              # parte 5: mesario, analista e administrador
    ├── 05-dados-e-testes.sql                      # dados de exemplo e testes de cada perfil
    └── 06-explain-com-muitos-votos.sql            # EXPLAIN com 100.000 votos (desfeito ao final)
```

A pasta `resolucao-original/` guarda **sem alterações** os arquivos exatamente como foram feitos na aula, e `resolucao/` e `python/` guardam a versão **corrigida**. O que mudou está em [Correções aplicadas](#correções-aplicadas). A pasta `sql/` traz a mesma resolução dividida nas partes do enunciado, em scripts que **rodam do começo ao fim e podem ser repetidos**, mais os testes que o arquivo original não tinha.

## O modelo

```
eleitores                   votos                        candidatos
─────────────               ───────────────────          ───────────────
id_eleitor  PK  ◄────────── id_eleitor    FK             id_candidato PK
nome                        id_candidato  FK ──────────►  nome
curso                       id_voto       PK             partido
votou (boolean)             data_hora (padrão: agora)    curso
```

Um eleitor tem no máximo um voto (regra aplicada pela função `registrar_voto`, e não por uma restrição `UNIQUE` na tabela), e cada voto aponta para um eleitor e um candidato.

## Conceitos

### Função como única porta de entrada: `SECURITY DEFINER`

O enunciado manda que os votos **não** sejam inseridos direto em `votos`. Mas o mesário precisa conseguir votar. Como as duas coisas ficam juntas? O mesário **não recebe `INSERT`** na tabela; recebe apenas `EXECUTE` na função `registrar_voto`, e a função roda com as permissões do **dono** (`SECURITY DEFINER`), não as de quem chama.

| | `SECURITY INVOKER` (padrão) | `SECURITY DEFINER` |
|---|---|---|
| A função roda com as permissões de | quem a chama | quem a criou (o dono) |
| Uso típico | funções "comuns" | dar acesso controlado a dados que o chamador não pode tocar direto |
| Cuidado | — | fixar o `search_path` (`SET search_path = public, pg_temp`) e retirar o `EXECUTE` do público |

**Por que retirar o `EXECUTE` do público:** no PostgreSQL, toda função nova pode ser executada por **qualquer usuário** (`PUBLIC`) por padrão. Em uma função `SECURITY DEFINER` isso seria um buraco: qualquer um registraria votos com as permissões do dono. Por isso o `04-usuarios-e-privilegios.sql` faz `REVOKE EXECUTE ... FROM PUBLIC` e só então dá `EXECUTE` ao mesário.

### Concorrência: `SELECT ... FOR UPDATE`

Se dois mesários registram o voto do **mesmo eleitor ao mesmo tempo**, as duas chamadas leem `votou = false` antes de qualquer uma gravar, e as duas votam. O `FOR UPDATE` trava a linha do eleitor até o fim da transação: a segunda chamada espera a primeira terminar, lê `votou = true` e recusa. Testado com duas conexões simultâneas (ver abaixo).

### Privilégios por perfil

| Usuário | Pode | Não pode |
|---|---|---|
| `mesario` | executar `registrar_voto`; consultar `eleitores` e `candidatos` | inserir em `votos`; alterar candidatos; excluir registros; consultar `votos` |
| `analista` | `SELECT` em `votos`; executar `total_votos_candidato`, `vencedor_eleicao` e `percentual_votos` | registrar votos; consultar `eleitores` e `candidatos` diretamente; alterar qualquer coisa |
| `administrador` | tudo (banco, schema, tabelas, sequences e funções) | — |

## Atividades práticas

Os resultados abaixo foram gerados executando os scripts da pasta `sql/` em um PostgreSQL 16.15.

### Testes funcionais (`sql/05-dados-e-testes.sql`)

Cadastra 5 eleitores e 3 candidatos e registra os votos **pelo mesário**:

| Chamada | Resultado |
|---|---|
| `registrar_voto(1, 1)`, `(2, 1)`, `(3, 2)`, `(4, 1)` e `(5, 3)` | `Voto confirmado com sucesso!` |
| `registrar_voto(1, 2)` (eleitor 1 de novo) | `Erro: O eleitor já realizou o seu voto e não pode votar novamente.` |
| `registrar_voto(99, 1)` | `Erro: Eleitor não cadastrado no sistema.` |
| `registrar_voto(5, 99)` | `Erro: Candidato não cadastrado no sistema.` |

Apuração, feita pelo **analista**:

| Candidato | Votos | Percentual |
|---|---|---|
| 1 — Ana Souza | 3 | 60,00 |
| 2 — Bruno Lima | 1 | 20,00 |
| 3 — Carla Mendes | 1 | 20,00 |

`vencedor_eleicao()` devolve `Ana Souza`. Testes de **permissão** (cada usuário tenta o que pode e o que não pode, via `SET ROLE`):

| Usuário | Comando | Resultado |
|---|---|---|
| `mesario` | `insert into votos ...` | **Negado** (`permission denied for table votos`) |
| `mesario` | `select count(*) from votos` | **Negado** |
| `mesario` | `update candidatos ...` / `delete from eleitores ...` | **Negado** |
| `mesario` | `select count(*) from candidatos` | OK (dados básicos) |
| `analista` | `total_votos_candidato`, `percentual_votos`, `vencedor_eleicao` | OK |
| `analista` | `registrar_voto(5, 1)` | **Negado** (`permission denied for function registrar_voto`) |
| `analista` | `select count(*) from eleitores` | **Negado** |
| `administrador` | contar, inserir e excluir candidato | OK |

**Concorrência:** duas conexões chamam `registrar_voto` para o mesmo eleitor, com meio segundo de diferença e a primeira ainda sem fazer `COMMIT`. A segunda espera e responde `Erro: O eleitor já realizou o seu voto...`; no fim há **1** voto desse eleitor. Com a função do arquivo original (sem `FOR UPDATE`), o mesmo teste termina com **2** votos do mesmo eleitor.

### Índices (`sql/03-indices.sql` e `sql/06-explain-com-muitos-votos.sql`)

Os três índices pedidos no enunciado (`id_eleitor`, `id_candidato` e `data_hora` em `votos`) já existiam no arquivo da aula, mas o `EXPLAIN ANALYZE` dele rodava com a tabela vazia, e o planejador nem olha índices nesse caso. O script 06 carrega 100.000 votos (dentro de uma transação que termina em `ROLLBACK`, então nada fica no banco) e compara:

| Consulta | Sem índice | Com índice |
|---|---|---|
| Votos de um candidato (`count(*) ... WHERE id_candidato = ...`, 10.000 linhas) | Seq Scan, ~8,1 ms | Bitmap Index Scan em `idx_votos_candidato`, ~2,9 ms |
| Votos de um eleitor (`WHERE id_eleitor = 5000`, 1 linha) | Seq Scan, ~6,8 ms | Index Scan em `idx_votos_eleitor`, ~0,02 ms |
| Votos em 5 minutos (`WHERE data_hora BETWEEN ...`, 903 linhas) | Seq Scan, ~7,9 ms | Bitmap Index Scan em `idx_votos_data_hora`, ~0,2 ms |

Os tempos variam de máquina para máquina. O ganho é enorme quando a consulta devolve **poucas** linhas (eleitor e intervalo) e modesto quando devolve uma fração grande da tabela (candidato: 10% dos votos).

### Sistema em Python (`python/urna_eletronica.py`)

Menu no terminal com login (usuário e senha do **PostgreSQL**), cadastro/listagem/exclusão de candidatos e de eleitores, registro de voto e as três apurações. O que cada perfil consegue fazer depende só das permissões do banco: por exemplo, entrando como `mesario`, a opção 7 (registrar voto) funciona e as opções 3 (excluir candidato) e 8 (total de votos) devolvem `permission denied`, que o programa mostra sem encerrar.

```bash
pip install psycopg2-binary
python python/urna_eletronica.py
# Usuário: mesario   Senha: (a do CREATE USER; nos scripts de demonstração é senha_demo_mesario)
```

Host, porta e banco são `localhost`, `5432` e `urna_eletronica`; para mudar, defina `PGHOST`, `PGPORT` e `PGDATABASE`.

## Correções aplicadas

### SQL (`resolucao/atividade_urna_eletronica_postgresql.sql`)

Executado como estava, o arquivo **não entregava o que o enunciado pede**: o mesário não conseguia votar e o analista não conseguia apurar o vencedor.

| Parte | Problema no arquivo original | Correção |
|---|---|---|
| 2 | `registrar_voto` rodava com as permissões de quem chamava. O mesário (sem `INSERT` em `votos` nem `UPDATE` em `eleitores`) recebia `ERROR: permission denied for table votos`. O comentário do arquivo supunha que dar acesso à sequence bastaria; não basta | `SECURITY DEFINER` com `SET search_path = public, pg_temp` |
| 2 | Duas chamadas simultâneas para o mesmo eleitor registravam **dois votos** (a checagem de `votou` e a gravação não eram atômicas) | `SELECT ... FOR UPDATE` na linha do eleitor |
| 2 | Candidato inexistente: o `INSERT` falhava com um erro de chave estrangeira (`violates foreign key constraint`), sem a mensagem amigável que as outras checagens têm | Checagem explícita: `Erro: Candidato não cadastrado no sistema.` |
| 3 | `vencedor_eleicao()` faz `JOIN` com `candidatos`, tabela em que o analista não tem permissão: `ERROR: permission denied for table candidatos` | `SECURITY DEFINER` com `search_path` fixo |
| 3 | Empate entre candidatos devolvia um deles ao acaso | Desempate pelo menor `id_candidato` |
| 5 | Com as funções `SECURITY DEFINER`, o `EXECUTE` aberto ao público permitiria a qualquer usuário registrar votos | `REVOKE EXECUTE ... FROM PUBLIC` nas quatro funções antes dos `GRANT` |
| 5 | `revoke update, delete on candidatos from mesario` não tem efeito (nada foi concedido antes) | Mantido como documentação e ampliado a `insert`; comentário explica |
| 5 | `grant usage, select on all sequences ... to mesario` não é necessário (o `INSERT` acontece dentro da função, com o dono) | Removido |
| 5 | `grant all privileges on database urna_eletronica` pressupõe um banco que o arquivo não cria (sem ele, o comando falha com `database "urna_eletronica" does not exist`) | `CREATE DATABASE` em `sql/00-criar-banco.sql`; `GRANT CONNECT` explícito para cada perfil (o PostgreSQL já dá `CONNECT` a todos por padrão; fica como documentação) |
| 5 | `CREATE USER` falha se o usuário já existe (e usuários são do servidor, não do banco) | Criação só se não existir |
| 4 | O `EXPLAIN ANALYZE` rodava com a tabela vazia, sem mostrar efeito algum dos índices | `sql/06-explain-com-muitos-votos.sql` |

As partes 1 (tabelas) e 3 (`total_votos_candidato` e `percentual_votos`) já estavam corretas.

### Python (`python/urna_eletronica.py`)

| Ponto | Problema no arquivo original | Correção |
|---|---|---|
| Senha | Digitada com `input` (aparece na tela) | `getpass` |
| Comentários | Sobras de texto colado (`# CRUD CANDIDATOS [cite: 70]` e semelhantes) | Removidas |
| Listagens e apuração | Sem tratamento de erro: um `permission denied` encerrava o programa com um traceback (e deixava a transação abortada) | `try/except` com `rollback` e mensagem |
| Exclusão | Escrevia "Operação de exclusão concluída" mesmo quando nenhum registro tinha aquele ID | Informa se excluiu ou se o ID não existe |
| Conexão | Host, porta e banco fixos | Valores padrão iguais aos de antes, que podem ser trocados por variáveis de ambiente |

O arquivo original não tinha senha escrita no código, e as opções do menu e as consultas são as mesmas.

### Observação de projeto (sem correção)

A tabela `votos`, como o enunciado a define (`id_eleitor` e `id_candidato` juntos), liga cada voto ao eleitor: quem consegue ler `votos` (o analista, por exemplo) vê **em quem cada pessoa votou**. Em uma urna de verdade o voto é secreto, e a solução usual é separar "quem votou" de "o que foi votado". Como o enunciado pede exatamente essa estrutura, ela foi mantida.

## Como executar

**Pelo pgAdmin**

1. Conecte-se ao banco `postgres` e execute o `sql/00-criar-banco.sql` (selecione o comando e pressione F5).
2. Conecte-se ao banco `urna_eletronica` e execute, **em ordem**, os arquivos `01` a `05` (abra cada um na Query Tool e pressione F5). O `06` é opcional e deve ser executado de uma vez, sem selecionar trechos.
3. Os resultados dos testes (`NOTICE: OK` / `NOTICE: NEGADO`) aparecem na aba **Messages**.

**Pelo psql**

```bash
psql -U postgres -f sql/00-criar-banco.sql
for f in 01-tabelas 02-funcoes 03-indices 04-usuarios-e-privilegios 05-dados-e-testes 06-explain-com-muitos-votos; do
  psql -U postgres -d urna_eletronica -f sql/$f.sql
done
```

Em alternativa, o arquivo único `resolucao/atividade_urna_eletronica_postgresql.sql` executa as partes 1 a 5 de uma vez.

> Os usuários `mesario`, `analista` e `administrador` têm senhas de demonstração (`senha_demo_...`), válidas só para o laboratório local, e valem para o servidor inteiro. Em um sistema real, use senhas fortes e guarde-as fora do código.
