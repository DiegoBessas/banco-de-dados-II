# Aula 01 — Índices e privilégios (GRANT/REVOKE)

Primeira aula da disciplina de **Banco de Dados II**. A aula tem duas metades. Na primeira, os **índices**: estruturas que o PostgreSQL consulta para achar linhas sem varrer a tabela inteira, os tipos mais comuns (B-Tree, Hash, composto, parcial e funcional) e o `EXPLAIN ANALYZE` para conferir se um índice está mesmo sendo usado. Na segunda, o **controle de acesso**: criar usuários e dar ou retirar permissões com `GRANT` e `REVOKE`. A aula fecha com uma **atividade avaliativa** de 18 itens que junta as duas partes.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | PostgreSQL (testado na versão 16.15) |
| Ferramentas | pgAdmin e psql; Python (Faker e psycopg2) para gerar dados e praticar privilégios |
| Material de origem | Slides (8 páginas), enunciado da atividade avaliativa (1 página), scripts SQL feitos na aula e programas Python da prática |

## Conteúdo desta pasta

```
aula-01-indices-e-privilegios/
├── README.md
├── material/
│   ├── slides-aula-01-indices-e-privilegios.pdf   # slides da aula (original, sem alterações)
│   ├── enunciado-atividade-avaliativa.pdf          # enunciado dos 18 itens (original, sem alterações)
│   └── errata-slides.md                            # o que não executa nos slides e no enunciado, com a correção
├── resolucao/                                      # arquivos feitos na aula, já corrigidos
│   ├── atividade_avaliativa_indices_privilegios.sql
│   ├── exercicio_privilegio.sql
│   └── exercicio_index.sql
├── resolucao-original/                             # os mesmos arquivos, como foram feitos na aula
├── python/                                         # programas Python da aula, sem senha no código
│   ├── gerar_clientes_fake.py                      # gera clientes falsos (exercício dos 100.000 registros)
│   ├── cadastro.py                                 # INSERT de cliente com um usuário de permissões limitadas
│   └── crud.py                                     # menu CRUD para ver cada permissão fazer diferença
└── sql/                                            # scripts executáveis, numerados
    ├── 00-criar-bancos.sql                         # cria os 5 bancos da aula
    ├── 01-exemplos-indices.sql                     # slides: B-Tree, Hash, composto, parcial, funcional e EXPLAIN
    ├── 02-exercicio-clientes-100k.sql              # exercício dos slides: 100.000 clientes e índice funcional
    ├── 03-atividade-avaliativa.sql                 # atividade avaliativa: índices, GRANT e REVOKE (18 itens)
    ├── 04-exercicio-privilegios-empresa.sql        # exercício da empresa de software (admin, dev e read)
    ├── 05-aula-grant-slides.sql                    # demonstração dos slides com o usuario_teste
    ├── 06-limpeza.sql                              # apaga bancos e usuários de teste (opcional)
    └── 07-pratica-privilegios-python.sql           # cenário da prática com cadastro.py e crud.py
```

A pasta `resolucao-original/` guarda, **sem alterações**, os arquivos exatamente como foram feitos na aula, e `resolucao/` guarda a versão **já corrigida**: o que mudou de uma para a outra está em [Correções aplicadas](#correções-aplicadas). A pasta `sql/` traz os mesmos exercícios em scripts que **rodam do começo ao fim e podem ser repetidos**, com dados maiores (100.000 linhas) para os índices aparecerem de verdade nos planos de execução. Os dados falsos são gerados em SQL puro, então nada depende do Python; o script em `python/` é a versão da aula.

## Conceitos

### Índices

Um índice é uma estrutura auxiliar que guarda os valores de uma ou mais colunas de forma ordenada (ou espalhada, no caso do Hash) junto com a localização das linhas. Sem ele, o PostgreSQL faz uma **varredura sequencial** (`Seq Scan`): lê a tabela inteira para achar as linhas. Com ele, vai direto às linhas certas (`Index Scan` ou `Bitmap Index Scan`). O preço é espaço em disco e um custo extra a cada `INSERT`, `UPDATE` e `DELETE`, porque o índice também precisa ser atualizado.

| Tipo | Como criar (exemplo dos slides) | Serve para | Observação |
|---|---|---|---|
| **B-Tree** (padrão) | `CREATE INDEX idx_nome ON produtos (nome);` | Igualdade, intervalos (`<`, `>`, `BETWEEN`), `ORDER BY` | O tipo usado quando não se diz nada; é o que o PostgreSQL cria sozinho para `PRIMARY KEY` e `UNIQUE` |
| **Hash** | `CREATE INDEX idx_preco_hash ON produtos USING HASH (preco);` | Só igualdade (`=`) | Não atende `>` nem `<`; sem o `USING HASH` o índice criado é um B-Tree |
| **Composto** | `CREATE INDEX idx_nome_preco ON produtos (nome, preco);` | Consultas que filtram pelas duas colunas, ou só pela primeira | A **ordem** das colunas importa: serve para `WHERE nome = ...` e para `WHERE nome = ... AND preco ...`, mas não para `WHERE preco = ...` sozinho |
| **Parcial** | `CREATE INDEX idx_parcial ON produtos (preco) WHERE preco > 100;` | Consultas que sempre filtram o mesmo subconjunto | Fica muito menor: no teste com 100.000 produtos, 64 kB contra cerca de 4 MB do índice na tabela inteira. Só é usado se a consulta tiver uma condição que implique o filtro do índice |
| **Funcional** | `CREATE INDEX idx_nome_lower ON produtos (LOWER(nome));` | Consultas que usam a **mesma expressão** do índice | A consulta precisa escrever `LOWER(nome)`; `WHERE nome = ...` não usa esse índice |

### `EXPLAIN ANALYZE`

`EXPLAIN` mostra o **plano** que o PostgreSQL escolheu; `EXPLAIN ANALYZE` também **executa** a consulta e mostra o tempo real. O que olhar:

- `Seq Scan on tabela`: varredura da tabela inteira; `Rows Removed by Filter` diz quantas linhas foram lidas à toa.
- `Index Scan using idx_x` e `Bitmap Index Scan on idx_x`: o índice foi usado.
- `cost=0.42..8.44`: custo estimado (unidade arbitrária do planejador; serve para comparar planos, não é tempo).
- `Execution Time`: tempo real em milissegundos (varia de máquina para máquina e de uma execução para outra).

O planejador **escolhe** o plano pelo custo: ter um índice não garante o uso. Em tabelas pequenas ou quando a consulta devolve boa parte das linhas, o `Seq Scan` é mais barato e é o escolhido, o que é correto. Rode `ANALYZE tabela;` depois de carregar muitos dados, para o planejador conhecer a distribuição.

### Privilégios: `GRANT` e `REVOKE`

Um usuário (`CREATE USER`) nasce sem permissão nenhuma sobre as tabelas dos outros. O `GRANT` concede e o `REVOKE` retira.

| Comando | Efeito |
|---|---|
| `GRANT SELECT ON tabela TO usuario` | Leitura |
| `GRANT SELECT, INSERT, UPDATE ON tabela TO usuario` | Leitura e escrita (sem apagar) |
| `GRANT ALL PRIVILEGES ON tabela TO usuario` | Todos os privilégios **da tabela** |
| `GRANT ... WITH GRANT OPTION` | O usuário pode repassar a permissão |
| `REVOKE SELECT ON tabela FROM usuario` | Retira só o `SELECT` |
| `REVOKE ALL PRIVILEGES ON tabela FROM usuario` | Retira tudo da tabela |

Pontos que costumam surpreender, todos testados nos scripts desta pasta:

- **Sequence do `serial`.** `INSERT` na tabela não basta quando o `id` é `serial`: o usuário também precisa de `GRANT USAGE, SELECT ON SEQUENCE tabela_id_seq`. Sem isso: `ERROR: permission denied for sequence ...`. O `GRANT ALL PRIVILEGES ON TABLE` **não** inclui as sequences.
- **Banco e schema.** Para o usuário entrar e enxergar as tabelas, ele também precisa de `CONNECT` no banco e `USAGE` no schema `public`.
- **`UPDATE` e `DELETE` com `WHERE`** precisam também de `SELECT`, porque a condição lê as colunas.
- **Usuários são do servidor, não do banco.** Um `CREATE USER` vale para todos os bancos do PostgreSQL; por isso os scripts criam o usuário só se ele ainda não existir, e o `06-limpeza.sql` os apaga.
- **Conferir o que um usuário tem:** `SELECT grantee, privilege_type FROM information_schema.role_table_grants WHERE table_name = 'tabela';`
- **Testar como outro usuário sem reconectar:** `SET ROLE usuario;` ... `RESET ROLE;` (usado nos scripts no lugar da segunda conexão do pgAdmin).

## Atividades práticas

Os resultados abaixo foram gerados executando os scripts da pasta `sql/` em um PostgreSQL 16.15. Os **tempos** variam conforme a máquina; o que importa é o tipo de plano e a ordem de grandeza.

### Exemplos dos slides (`sql/01-exemplos-indices.sql`, banco `aula_indices`)

Tabela `produtos` com 100.000 linhas (`nome` = `Produto 1`... `Produto 100000`; 98% com preço de 1 a 100 e 2% de 2.000 a 10.000):

| Consulta | Índice disponível | Plano | Tempo (aprox.) |
|---|---|---|---|
| `WHERE nome = 'Produto 50000'` | nenhum | Seq Scan (lê as 100.000 linhas) | 25 a 30 ms |
| `WHERE nome = 'Produto 50000'` | B-Tree `idx_nome` | Index Scan | 0,06 ms |
| `WHERE nome >= 'Produto 9999' AND nome < 'Produto 99999'` | B-Tree | Index Scan (intervalo) | 0,03 ms |
| `WHERE preco = 3500.00` | Hash | Bitmap Index Scan no `idx_preco_hash` | 0,03 ms |
| `WHERE preco > 9000` | só o Hash | **Seq Scan**: o Hash não atende `>` | 14 ms |
| `WHERE nome = ... AND preco > 0` | composto `idx_nome_preco` | Index Scan | 0,05 ms |
| `WHERE preco > 5000` | parcial `idx_parcial` (`preco > 100`) | Bitmap Index Scan no parcial | 0,3 ms |
| `WHERE preco < 50` | parcial | **Seq Scan**: a condição não implica o filtro do índice | 27 ms |
| `WHERE lower(nome) = 'produto 50000'` | funcional `idx_nome_lower` | Index Scan | 0,05 ms |

Tamanho dos índices da tabela (consulta ao final do script): chave primária 4.408 kB; Hash 4.112 kB; composto 3.984 kB; `idx_nome` e `idx_nome_lower` 3.104 kB cada; **parcial 64 kB**.

### Exercício dos 100.000 clientes (`sql/02-exercicio-clientes-100k.sql`, banco `aula_clientes_100k`)

É o exercício dos slides: criar a tabela, gerar 100.000 clientes falsos, consultar `lower(nome)`, criar o índice funcional e conferir o plano. O resultado traz uma lição que o enunciado não deixa à vista:

| Consulta | Antes do índice | Depois de `idx_nome_lower` |
|---|---|---|
| `lower(nome) = '%pedro%'` (**como está no slide**) | Seq Scan, **0 linhas** (o `=` não entende o `%`) | Bitmap Index Scan, 0,07 ms, **0 linhas** |
| `lower(nome) LIKE '%pedro%'` (como foi feito na aula) | Seq Scan, 70 a 85 ms, 5.543 linhas | **Seq Scan de novo**, 70 ms: o B-Tree não atende `LIKE` com `%` no início |
| `lower(nome) = 'pedro silva'` (igualdade de verdade) | Seq Scan | Bitmap Index Scan, 0,8 ms, 349 linhas |
| `lower(nome) LIKE '%pedro%'` com **GIN + `pg_trgm`** | — | Bitmap Index Scan, 10 ms, 5.543 linhas |
| `lower(nome) LIKE 'pedro s%'` com `text_pattern_ops` | — | Bitmap Index Scan, 2,4 ms, 1.078 linhas |

Conclusão: o índice funcional resolve a **igualdade** em `lower(nome)`. Para achar um texto **dentro** do nome (`LIKE '%...%'`), o caminho é a extensão `pg_trgm` com um índice GIN; para **prefixo** (`LIKE 'pedro%'`), um índice `text_pattern_ops`. A extensão `pg_trgm` acompanha o PostgreSQL e é criada com `CREATE EXTENSION pg_trgm;`.

O `python/gerar_clientes_fake.py` é a versão em Python (Faker pt_BR) da geração dos dados, com inserção em lotes (`execute_values`): 100.000 registros em cerca de 10 segundos. Os nomes de Faker são diferentes dos do script SQL, então as contagens de linhas acima valem para o script SQL.

### Atividade avaliativa (`sql/03-atividade-avaliativa.sql`, banco `atividade_bd`)

Os 18 itens do enunciado, em ordem. Resumo do que cada bloco demonstra:

| Itens | Assunto | Resultado conferido |
|---|---|---|
| 1 a 3 | Banco, tabela `vendas`, índice B-Tree em `data_venda` e índice **Hash** em `cliente_id` | `idx_cliente_id_hash` aparece como `USING hash` em `pg_indexes` |
| 4 e 5 | Tabela `clientes` e índice funcional em `LOWER(nome)` | O texto explica por que melhora: o banco deixa de aplicar `LOWER()` em cada linha |
| 6 e 7 | Tabela `produtos`, índice parcial `preco > 100` e **1.000 registros** | 950 produtos abaixo de 100 e 50 acima |
| 8 | `EXPLAIN ANALYZE` com o índice recém-criado | Com índices desligados: Seq Scan, custo 19,50. Com o índice parcial: Bitmap Index Scan, custo 16,08 (mais barato). `preco < 50` não usa o parcial |
| 9 a 13 | Usuários `analista`, `editor`, `gestor`, `dev_user` e `admin_user` e seus `GRANT` | Tabela de privilégios por usuário, via `information_schema.role_table_grants` |
| 14 a 18 | `REVOKE` e o erro esperado (`permission denied for table categorias`, SQLSTATE 42501) | Mesma tabela após as revogações: `analista`, `editor` e `dev_user` ficam sem nada; o `admin_user` perde só o `DELETE` |

### Exercício da empresa de software (`sql/04-exercicio-privilegios-empresa.sql`, banco `empresa_db`)

Três perfis sobre a tabela `clientes`: `admin_user` (controle total), `dev_user` (cria tabelas e faz CRUD) e `read_user` (só `SELECT`). Ao final, o script faz cada usuário **tentar** comandos e mostra o resultado:

| Usuário | Comando | Resultado |
|---|---|---|
| `read_user` | `select * from clientes` | OK |
| `read_user` | `insert into clientes ...` | **Negado** (`permission denied for table clientes`) |
| `dev_user` | `insert`, `update`, `delete` em `clientes` | OK |
| `dev_user` | `create table` / `drop table` no schema `public` | OK |
| `admin_user` | `create table` / `drop table` | OK |

### Demonstração dos slides com `usuario_teste` (`sql/05-aula-grant-slides.sql`, banco `aula_grant`)

Reproduz os 14 passos dos slides em um único script, usando `SET ROLE` no lugar da segunda conexão do pgAdmin: sem permissão, o `SELECT` é negado; depois do `GRANT SELECT`, passa; o `INSERT` continua negado até o `GRANT INSERT` (**mais a sequence**); depois do `REVOKE ALL`, tudo volta a ser negado. A consulta de verificação ao final não devolve nenhuma linha para o `usuario_teste`.

### Prática com Python (`sql/07-pratica-privilegios-python.sql`, banco `bd2_aula2`)

Os programas `python/cadastro.py` e `python/crud.py` se conectam como o usuário `dante`, que começa **sem nenhuma permissão** na tabela `clientes`. A ideia da prática é conceder e retirar permissões e ver qual opção do menu passa a funcionar ou a falhar (`SELECT` para listar, `INSERT` para criar, e assim por diante). O script SQL monta o cenário e o testa antes.

## Correções aplicadas

### Atividade avaliativa (`resolucao/atividade_avaliativa_indices_privilegios.sql`)

| Item | Problema no arquivo original | Correção |
|---|---|---|
| 3 | `create index idx_cliente_id_hash on vendas (cliente_id)` não tem `USING HASH`: o índice criado era um **B-Tree**, e não um Hash como o item pede | `create index ... on vendas using hash (cliente_id)` |
| 7 | O item pede **1.000 registros**, mas só foram inseridos 3 produtos | Inserção de 1.000 produtos (950 abaixo de 100,00 e 50 acima) |
| 8 | Com 3 linhas, o `EXPLAIN ANALYZE` sempre mostra `Seq Scan`, e o item pede para observar a mudança para `Index Scan` | Com os 1.000 registros do item 7 e `ANALYZE`, o índice parcial passa a ser usado; o script mostra o plano com e sem índice |
| 12 | O enunciado pede o usuário `dev_user`; o arquivo criou `usuario_dev` | Usuário renomeado para `dev_user` (também no item 17) |
| 13 e 18 | O enunciado pede `admin_user`; o arquivo criou `usuario_admin` | Usuário renomeado para `admin_user` |
| 16 | `revoke select on categorias ...` falha porque a tabela **`categorias` não existe** em nenhum ponto do arquivo (nem do enunciado), e o erro esperado só estava em comentário | A tabela é criada no item, e o acesso como `analista` é feito com `SET ROLE` dentro de um bloco que captura o erro `42501` |

Os itens 1, 2, 4, 5, 6, 9, 10, 11, 14, 15 e 17 já estavam corretos. Um complemento que não é correção: o `INSERT` pelos usuários `editor`, `dev_user` e `admin_user` precisa de permissão nas sequences (`grant usage, select on all sequences in schema public`), incluída apenas na versão de `sql/`.

### Exercício de privilégios (`resolucao/exercicio_privilegio.sql`)

O arquivo original começava no **exercício 02**; faltava o `CREATE DATABASE empresa_db` (exercício 01), e por isso os `GRANT ... ON DATABASE empresa_db` falhavam com `database "empresa_db" does not exist`. O comando foi acrescentado no início (para executar sozinho, conectado ao `postgres`). Os `GRANT` já estavam corretos: o `dev_user` recebe até a sequence `clientes_id_seq`, que é o detalhe que costuma ficar de fora.

### Exercício dos índices (`resolucao/exercicio_index.sql`)

O arquivo estava coerente com o que foi feito na aula, mas o exercício 5 e 6 **não mostra o índice sendo usado**: a consulta `LIKE '%pedro%'` continua em `Seq Scan` depois do `CREATE INDEX`, o que não é um erro do arquivo e sim uma limitação do B-Tree. Foram acrescentados, como observação, a consulta de igualdade (que usa o índice) e a alternativa com `pg_trgm`. Os comentários dos exercícios 2 e 3 explicam a origem do script Python e a diferença para o slide.

### Programas Python (`python/`)

| Arquivo | Alteração |
|---|---|
| `cadastro.py`, `crud.py` | Host, banco, usuário e **senha** passaram a vir de variáveis de ambiente (`PGHOST`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`). Nos arquivos originais a senha do banco estava escrita no código; por isso eles **não foram publicados**. O restante do código não mudou |
| `gerar_clientes_fake.py` (do `test-faker.py` original) | Mesma troca da senha por variável de ambiente; os 100.000 registros passaram a ser inseridos em **lotes** (`execute_values`) em vez de um `INSERT` por vez (muito mais rápido); comentários que não batiam com o código ("10000 registros", "limitar a 50 caracteres" para campos de 100) foram ajustados |

Os arquivos `.venv` (ambientes virtuais do Python, com milhares de arquivos do Faker e do psycopg2) e a pasta `.vscode` também ficaram de fora: são recriados com `pip install` e não fazem parte do trabalho.

## Como executar

**Pelo pgAdmin**

1. Conecte-se ao banco `postgres`, abra a Query Tool e execute o `sql/00-criar-bancos.sql` **um comando por vez** (selecione o `create database` e pressione F5).
2. Para cada script, conecte-se ao banco indicado no cabeçalho dele (`aula_indices`, `aula_clientes_100k`, `atividade_bd`, `empresa_db`, `aula_grant` ou `bd2_aula2`), abra o arquivo na Query Tool e execute tudo (F5). Para ver o resultado de um `EXPLAIN ANALYZE`, execute-o sozinho.
3. Os avisos (`NOTICE: OK` / `NOTICE: NEGADO`) aparecem na aba **Messages**.

**Pelo psql**

```bash
psql -U postgres -f sql/00-criar-bancos.sql
psql -U postgres -d aula_indices        -f sql/01-exemplos-indices.sql
psql -U postgres -d aula_clientes_100k  -f sql/02-exercicio-clientes-100k.sql
psql -U postgres -d atividade_bd        -f sql/03-atividade-avaliativa.sql
psql -U postgres -d empresa_db          -f sql/04-exercicio-privilegios-empresa.sql
psql -U postgres -d aula_grant          -f sql/05-aula-grant-slides.sql
psql -U postgres -d bd2_aula2           -f sql/07-pratica-privilegios-python.sql
```

**Programas Python** (opcional): instale `pip install faker psycopg2-binary`, defina as variáveis de ambiente descritas no início de cada arquivo (a senha vem de `PGPASSWORD`, nunca do código) e execute `python python/gerar_clientes_fake.py`.

> Os usuários criados pelos scripts têm senhas de demonstração (`senha_demo_...`), servem apenas para o laboratório local e valem para o servidor inteiro. Para apagá-los, use o `sql/06-limpeza.sql`. Se o PostgreSQL responder `role "analista" cannot be dropped because some objects depend on it`, é porque outro banco do servidor (das aulas 03 a 05, por exemplo) ainda usa esse usuário: apague primeiro esses bancos, ou deixe o usuário como está.
