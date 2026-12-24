# Errata dos slides — Aula 01 (Índices e privilégios)

Os slides do professor (`slides-aula-01-indices-e-privilegios.pdf`) e o enunciado da atividade (`enunciado-atividade-avaliativa.pdf`) foram mantidos **sem alterações**. Este arquivo lista o que não funciona como está no PostgreSQL 16 (testado na versão 16.15) e traz a versão corrigida. Os scripts de [`../sql/`](../sql/) já usam o código corrigido. Os números são as páginas do PDF.

## Slides

| Página | Exemplo no slide | Problema | Correção |
|---|---|---|---|
| 2 | Exercício 3: `explain analyze select * from clientes where lower(nome) = '%pedro%'` | Com `=`, o `%` não é curinga: é só um caractere do texto. A consulta procura um nome que seja literalmente `%pedro%` e devolve **0 linhas**, antes e depois do índice. (O índice passa a ser usado nesse caso, mas a consulta não responde ao que se queria saber) | Igualdade de verdade: `lower(nome) = 'pedro silva'`. Para "contém": `lower(nome) like '%pedro%'`, que exige índice GIN com `pg_trgm` (ver abaixo) |
| 2 | Exercícios 4 a 6: criar `idx_nome_lower` e conferir o uso com `EXPLAIN ANALYZE` | Se a consulta do item 3 for trocada por `LIKE '%pedro%'` (como foi feito na aula), o índice B-Tree funcional **não é usado**: um B-Tree só atende `LIKE` com o curinga no fim (`'pedro%'`), e ainda assim apenas com `text_pattern_ops` quando o banco não usa o collation `C` | Resultados medidos em `../sql/02-exercicio-clientes-100k.sql`: `LIKE '%pedro%'` continua em Seq Scan; com `pg_trgm` + GIN passa a Bitmap Index Scan |
| 2 | "Criar índice para toda chave primária e estrangeira" | A chave primária **já ganha um índice automaticamente** (assim como `UNIQUE`). O que o PostgreSQL **não** cria sozinho é o índice das chaves estrangeiras | Índice manual só nas chaves estrangeiras: `create index on pedidos (cliente_id);` |
| 1 | "Hash ... mais rápidos do que B-Tree quando a busca é exclusivamente por igualdade" | Vale como regra geral, mas a diferença costuma ser pequena e o B-Tree atende igualdade **e** intervalo; por isso o B-Tree segue sendo a escolha padrão | Sem alteração de código; é uma observação |
| 1, 2 | Exemplos com a tabela `produtos` (`idx_nome`, `idx_preco_hash`, `idx_nome_preco`, `idx_parcial`, `idx_nome_lower`) e `EXPLAIN ANALYZE ... WHERE preco > 50` | A tabela `produtos` não é criada em nenhum slide, e sem dados não há como ver o índice sendo usado | Criada com 100.000 linhas em `../sql/01-exemplos-indices.sql` |
| 5 | `CREATE USER usuario_teste WITH PASSWORD ‘‘...’` | O texto do exemplo tem aspas curvas (`‘ ’`), geradas pelo editor de slides, e a aspa de abertura está duplicada; colado no pgAdmin, dá erro de sintaxe. A senha do exemplo é só de demonstração e **não é repetida neste repositório** | Aspas simples retas: `CREATE USER usuario_teste WITH PASSWORD 'sua_senha';` |
| 5 | Passo 4: "Criar um servidor de acesso" e a sequência de numeração (3, 4, 5...) | A numeração dos passos se repete (volta ao `3.` e ao `4.` dentro do passo 4) | Só de formatação |
| 7 | Passo 11: "dar permissões de escrita ... na tabela products" e passo 12: "faça um insert" | Dar `INSERT` na tabela **não basta** quando o `id` é `serial`: o `INSERT` usa a sequence `products_id_seq`, e o usuário falha com `ERROR: permission denied for sequence products_id_seq` | Conceder também `grant usage, select on sequence products_id_seq to usuario_teste;` (feito em `../sql/05-aula-grant-slides.sql`) |
| 7 | Passo 14: "retornar ao usuário 'conexao_usuario'" | A conexão se chama `conexao_usuario_teste` (nome definido no passo 5) | Só de nome |
| 8 | Exercício, item 4: "`dev_user`... pode criar, inserir, atualizar e excluir registros" | O texto diz "criar" sem dizer o quê: no script feito na aula foi interpretado como criar **tabelas** (`GRANT CREATE ON SCHEMA`) | Ver `../sql/04-exercicio-privilegios-empresa.sql` |

## Atividade avaliativa (enunciado)

| Item | Problema no enunciado | Como foi tratado |
|---|---|---|
| 3 | "Crie um índice HASH ... pelo campo cliente_id" | Correto no enunciado; o arquivo feito na aula não usou `USING HASH` (ver README da aula) |
| 12 e 13 | Pedem os usuários `dev_user` e `admin_user`, e o item 9 a 11 pede `analista`, `editor` e `gestor` com "Crie o usuário"; o item 12 diz "Conceda ao usuário dev_user" **sem pedir que ele seja criado** | Os scripts criam os cinco usuários |
| 16 | "Após revogar permissões do usuário analista em **categorias**" | A atividade não tem tabela `categorias` (as tabelas são `vendas`, `clientes` e `produtos`). O `REVOKE` falha com `relation "categorias" does not exist` | A tabela `categorias` é criada no próprio item 16 para ele poder ser executado |
| 7 e 8 | "Insira 1.000 registros" e "se houve mudança de Seq Scan para Index Scan" | Com 3 linhas o planejador nunca usa o índice (a tabela cabe em uma página). Só com as 1.000 linhas do item 7 o `EXPLAIN ANALYZE` mostra a diferença | Script insere os 1.000 registros antes do item 8 |

## Versão corrigida dos pontos principais

```sql
-- Slide, página 2 (exercício 3): igualdade de verdade
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) = 'pedro silva';

-- "Contém" com índice: extensão pg_trgm + índice GIN
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_nome_lower_trgm ON clientes USING gin (LOWER(nome) gin_trgm_ops);
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';

-- Slide, página 7 (passos 11 e 12): INSERT em tabela com serial precisa da sequence
GRANT SELECT, INSERT, UPDATE ON products TO usuario_teste;
GRANT USAGE, SELECT ON SEQUENCE products_id_seq TO usuario_teste;
```
