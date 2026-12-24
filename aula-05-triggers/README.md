# Aula 05 — Triggers (gatilhos) no PostgreSQL

Quinta aula da disciplina de **Banco de Dados II**, dedicada a **triggers**: funções que o PostgreSQL executa **automaticamente** quando acontece um `INSERT`, `UPDATE` ou `DELETE` em uma tabela. A pasta reúne os slides, os exemplos feitos em aula, uma **lista de 15 exercícios**, a **atividade AAPS** (um e-commerce com 10 triggers de `INSERT`) e as **questões 8 e 9 da prova da 2ª etapa**.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | PostgreSQL (testado na versão 16.15) |
| Ferramentas | pgAdmin ou psql |
| Material de origem | Slides (7 páginas), 2 enunciados (.docx), 4 arquivos SQL (exemplos da aula, lista, AAPS e prova) |

> Nos nomes dos arquivos de origem esta aula aparece como "Aula 3" (`BD2_Aula 3_Triggers.sql`, `BD2 - Aula 3 - Triggers.pdf`); nesta numeração do repositório, que segue a ordem das pastas do material, ela é a **aula 05**.

## Conteúdo desta pasta

```
aula-05-triggers/
├── README.md
├── material/
│   ├── slides-triggers.pdf                           # slides do professor (original, sem alterações)
│   ├── enunciado-lista-exercicios-triggers.docx      # lista de 15 exercícios (original)
│   ├── enunciado-atividade-aaps-ecommerce.docx       # atividade AAPS, 10 atividades de INSERT (original)
│   └── errata-slides.md                              # pontos dos slides que pedem um complemento
├── resolucao/                                        # arquivos feitos na aula, já corrigidos
│   ├── BD2_Aula_3_Triggers.sql                       # exemplos da aula (produtos, histórico, auditoria)
│   ├── Lista_Exercicios_Triggers.sql                 # os 15 exercícios
│   ├── Atividade_AAPS.sql                            # as 10 atividades do e-commerce
│   └── prova_etapa2.sql                              # questões 8 e 9 da prova
├── resolucao-original/                               # os mesmos quatro arquivos, como foram feitos, sem alterações
└── sql/                                              # scripts por tema, que rodam do começo ao fim e podem ser repetidos
    ├── 00-criar-bancos.sql                           # aula_triggers, lista_triggers, ecommerce_triggers, prova_triggers
    ├── 01-exemplos-dos-slides.sql                    # exemplos dos slides, com a consulta que mostra cada efeito
    ├── 02-lista-exercicios.sql                       # lista de exercícios + demonstrações extras
    ├── 03-atividade-aaps-ecommerce.sql               # atividade AAPS + conferência da ordem de disparo
    └── 04-prova-etapa2.sql                           # questões 8 e 9
```

`resolucao-original/` guarda **sem alterações** os arquivos exatamente como foram feitos (apenas com o fim de linha do Windows convertido), `resolucao/` guarda a versão **corrigida**, e as mudanças estão em [Correções aplicadas](#correções-aplicadas). Cada script de `sql/` usa um banco próprio, porque `produtos`, `clientes` e `pedidos` aparecem com colunas diferentes em cada atividade.

## Conceitos

### Duas peças: a função de gatilho e o trigger

```sql
-- 1) a função: contém a lógica e "retorna TRIGGER"
CREATE OR REPLACE FUNCTION fn_insert()
RETURNS TRIGGER AS $$
BEGIN
    NEW.preco_total := NEW.preco * NEW.estoque;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2) o trigger: diz QUANDO (BEFORE/AFTER), EM QUE EVENTO e EM QUAL TABELA a função roda
CREATE TRIGGER tg_insert
BEFORE INSERT ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_insert();
```

### `NEW` e `OLD`

| Operação | `NEW` (como a linha vai ficar) | `OLD` (como a linha era) |
|---|---|---|
| `INSERT` | existe | não existe |
| `UPDATE` | existe | existe |
| `DELETE` | não existe | existe |

### `BEFORE` x `AFTER`

| | Quando roda | Pode alterar a linha que está sendo gravada? | Uso típico |
|---|---|---|---|
| `BEFORE` | antes de gravar | sim, alterando `NEW` e retornando-o | validar, preencher e calcular campos |
| `AFTER` | depois de gravar | não (a linha já foi gravada) | auditoria, histórico, atualizar **outras** tabelas |

O que a função **retorna** importa: em `BEFORE ... FOR EACH ROW`, retornar `NEW` (ou `OLD` no `DELETE`) deixa a operação seguir, e retornar `NULL` **cancela** a operação naquela linha, sem erro. Em `AFTER`, o valor retornado é ignorado.

### `FOR EACH ROW` x `FOR EACH STATEMENT`

`FOR EACH ROW` dispara **uma vez por linha** afetada; `FOR EACH STATEMENT` dispara **uma vez por comando**, mesmo que o comando afete 0, 1 ou 100 linhas (e nesse caso não há `NEW` nem `OLD`). Conferido em `sql/01-exemplos-dos-slides.sql`: um `UPDATE` em 5 produtos deu **uma** mensagem do trigger de comando e **5** linhas gravadas no histórico pelo trigger de linha.

### Ordem de disparo: vários triggers no mesmo evento

Quando há **mais de um trigger** do mesmo momento (`BEFORE` ou `AFTER`) e do mesmo evento na mesma tabela, o PostgreSQL os executa em **ordem alfabética pelo nome do trigger**. Isso é fácil de esquecer, e foi justamente o que quebrou a atividade AAPS (veja abaixo). A consulta usada para conferir a ordem:

```sql
select tgname, case when tgtype & 2 = 2 then 'BEFORE' else 'AFTER' end as momento
from pg_trigger
where tgrelid = 'itens_pedido'::regclass and not tgisinternal
order by case when tgtype & 2 = 2 then 0 else 1 end, tgname;
```

### Dois jeitos de gerar o código do produto

O exercício 3 pede o código `PROD-<id>`. A resolução usa um trigger `AFTER INSERT` que faz um `UPDATE` na própria tabela. Também funciona (e é mais simples) um `BEFORE INSERT` que atribui `NEW.codigo := 'PROD-' || NEW.id`, porque o `id` do `SERIAL` já está preenchido quando o trigger `BEFORE` roda (conferido: `PROD-1`, `PROD-2`). Nesse caso não é necessário um segundo comando.

## Atividades práticas

### Exemplos da aula (`sql/01-exemplos-dos-slides.sql`)

Sequência executada e o que cada passo mostrou:

| Passo | Comando | Resultado |
|---|---|---|
| 1 | `INSERT` de Mouse (50,00 × 2) com `tg_insert` (BEFORE INSERT) | `preco_total = 100.00`, calculado pelo trigger |
| 2 | `UPDATE` do preço para 70 com `tg_update` (AFTER UPDATE) | histórico recebe 50 → 70; **`preco_total` continua 100.00** (o trigger de INSERT não roda no UPDATE) |
| 3 | `tg_insert` recriado como `BEFORE INSERT OR UPDATE`; preço para 80 | `preco_total = 160.00`; histórico recebe 70 → 80 |
| 4 | `DELETE` do Mouse com `tg_delete` (AFTER DELETE) | `auditoria_produtos` recebe o id, a data e o usuário |
| 5 | `INSERT` de 5 produtos de uma vez | `preco_total` preenchido nas 5 linhas (540,00 para a placa de vídeo) |
| 6 | `UPDATE produtos SET preco = preco + 10` com trigger `FOR EACH STATEMENT` | 1 mensagem de comando e 5 novas linhas de histórico (total 7) |

### Lista de 15 exercícios (`sql/02-lista-exercicios.sql`)

| Parte | Exercícios | Triggers criados |
|---|---|---|
| INSERT | 1 a 5 | data de cadastro automática; nome em maiúsculo; código `PROD-<id>`; `valor_total` do item de venda; baixa de estoque após o item |
| UPDATE | 6 a 10 | data de modificação; maiúsculo ao editar; histórico de preços; log de mudança de status do pedido (só se o status mudar); histórico de salário |
| DELETE | 11 a 15 | log de exclusão de produto (11, 12 e 14, cada um mais completo); exclusão de cliente (13); backup antes da exclusão (15) |

Resultados conferidos no final da execução:

| Tabela | O que foi gravado |
|---|---|
| `itens_venda` | 150,00 (50 × 3) e 200,00 (100 × 2): `valor_total` calculado pelo trigger |
| `produtos` (produto 1) | estoque 10 − 2 vendidos = 8 (o item de 3 unidades foi inserido antes de o trigger de estoque existir); nome `TECLADO MECANICO` (maiúsculo no UPDATE); `PROD-1`; `data_atualizacao` preenchida |
| `historico_precos` | 1 linha: 200,00 → 350,00 |
| `log_status_pedidos` | 1 linha: `PENDENTE` → `PAGO` (a mudança de outro campo do pedido não gravou nada) |
| `historico_salarios` | 1 linha: 4000,00 → 5000,00 |
| `produtos_excluidos` | **uma** linha por produto excluído (Cabo HDMI só com id/nome/data; Fone de Ouvido com usuário; Webcam e Hub USB com todas as colunas) |
| `produtos_backup` | o Hub USB, copiado **antes** da exclusão |
| `clientes_excluidos` | Carlos Silva |

O script ainda traz duas demonstrações extras no fim: a tentativa de excluir o produto 1 (que tem itens de venda) falha com violação de chave estrangeira e **nenhum log é gravado**, e a lista dos triggers ativos em `produtos`.

### Atividade AAPS — e-commerce (`sql/03-atividade-aaps-ecommerce.sql`)

Dez atividades de `INSERT`, em ordem crescente de dificuldade: data automática (clientes e pedidos), nome em maiúsculo, status padrão `PENDENTE`, subtotal, preço do produto buscado automaticamente, baixa de estoque, valor total do pedido (soma dos subtotais) e dois logs. Resultado final, depois de corrigir a ordem dos triggers:

| Item | Subtotal | Observação |
|---|---|---|
| 1 | 360,00 | inserido com preço 120,00 informado |
| 2 | 240,00 | inserido **sem** preço: o trigger buscou 120,00 e calculou 2 × 120 |
| 3 | 600,00 | |
| 4 | 120,00 | |
| 5 | 480,00 | |

`valor_total` do pedido 1 = **1.800,00**, igual à soma dos cinco subtotais. Estoque final do produto: 40 (partiu de 50; os itens 1 e 2 foram inseridos antes de existir o trigger de estoque, por isso só 10 unidades saíram).

### Prova da 2ª etapa, questões 8 e 9 (`sql/04-prova-etapa2.sql`)

Duas auditorias com `AFTER`: a **questão 8** grava em `clientes_auditoria` o id, o momento e o usuário de cada cliente **excluído**; a **questão 9** grava em `produtos_auditoria` cada produto **alterado**. Testados com a exclusão da cliente "ana silva" e a mudança de preço da "cadeira gamer": cada uma gerou uma linha nova com a data e hora e o usuário atual. O enunciado da prova não está no material, apenas esses dois trechos do arquivo de resolução.

## Correções aplicadas

### `resolucao/BD2_Aula_3_Triggers.sql`

| Problema no original | Correção |
|---|---|
| Faltava `;` depois dos três `CREATE TABLE`. O PostgreSQL juntava o `CREATE TABLE` ao `CREATE FUNCTION` seguinte e dava `syntax error at or near "CREATE"`; as tabelas não eram criadas e o resto do arquivo falhava em cascata (`relation "produtos" does not exist`) | `;` acrescentado nas três tabelas |
| `CREATE TRIGGER tg_insert` aparecia **duas vezes**; a segunda (que passa a valer também para `UPDATE`) falharia com `already exists` | `DROP TRIGGER tg_insert ON produtos;` antes da segunda criação |

### `resolucao/Lista_Exercicios_Triggers.sql`

As funções e os triggers foram mantidos; o que estava errado era o **roteiro de testes** e a convivência dos triggers de exclusão.

| Problema no original | Correção |
|---|---|
| Ex. 11: `DELETE FROM produtos WHERE id = 1` falhava com violação de chave estrangeira (o produto 1 tem itens de venda), e o resto do arquivo seguia sem o teste | Cada teste de exclusão insere o seu próprio produto e apaga por nome |
| Ex. 14 e 15 apagavam os ids 3 e 4, que **não existiam**: o `DELETE` não afetava nenhuma linha e os `SELECT` voltavam vazios, sem demonstrar nada | Produtos de teste inseridos antes (Webcam, Hub USB) |
| Ex. 9 e 10: as tabelas `pedidos` e `funcionarios` estavam vazias, então os `UPDATE` não alteravam nenhuma linha e o log ficava vazio | Inserção de uma cliente, um pedido e um funcionário antes do teste; o ex. 9 passou a testar também que **mudar outro campo não grava log** |
| Ex. 11, 12 e 14 são três triggers `AFTER DELETE` na mesma tabela. Como o 12 e o 14 "ajustam" o anterior, mas o antigo não era apagado, **os três disparavam**: cada exclusão gravava linhas duplicadas em `produtos_excluidos` (conferido: 2 linhas para um único produto apagado) | `DROP TRIGGER IF EXISTS` do trigger antigo antes de criar o que o substitui |
| Ex. 3: o produto inserido antes do trigger (id 1) ficava com `codigo` nulo | `UPDATE produtos SET codigo = 'PROD-' || id WHERE codigo IS NULL;` |
| Ex. 13 apagava o cliente de id 1. Funcionava, mas com os pedidos que o ex. 9 passa a ter, apagar por id fixo poderia bater em um cliente com pedido (violação de chave estrangeira) | Apaga por nome (`Carlos Silva`), mesmo critério dos demais testes de exclusão |

### `resolucao/Atividade_AAPS.sql`

| Problema no original | Correção |
|---|---|
| **Ordem de disparo:** `trg_calcular_subtotal` (atividade 4) e `trg_preencher_preco_unitario` (atividade 5) são ambos `BEFORE INSERT` em `itens_pedido`, e rodam em ordem alfabética ('c' vem antes de 'p'). O subtotal era calculado com `preco_unitario` ainda **nulo** e só depois o preço era preenchido. Efeito observado: os itens 2 a 5, inseridos sem preço, ficaram com `subtotal` nulo, e o `valor_total` do pedido ficou em **360,00** em vez de **1.800,00** | Triggers renomeados `trg_1_preencher_preco_unitario` e `trg_2_calcular_subtotal`, para que o preço seja preenchido antes do cálculo |

### `resolucao/prova_etapa2.sql`

| Problema no original | Correção |
|---|---|
| Faltava `;` depois do `delete from clientes where nome = 'ana silva'` e do `update produtos set preco = 900.00 ...`; o `select` seguinte era lido como parte do mesmo comando (`syntax error at or near "select"`) | `;` acrescentado nos dois comandos |

### Observações de projeto (sem correção)

- A atividade 3 do AAPS **força** o status `PENDENTE` em todo pedido inserido, mesmo que o `INSERT` informe outro status; se a intenção fosse um *valor padrão*, o trigger deveria preencher só quando `NEW.status IS NULL` (ou a coluna deveria ter `DEFAULT 'PENDENTE'`). A atividade pede "definir o status como PENDENTE", e foi mantida assim.
- O trigger de estoque (atividade 6 do AAPS e exercício 5 da lista) não impede estoque negativo; uma validação seria um `BEFORE INSERT` que levanta uma exceção (`RAISE EXCEPTION`) quando `quantidade > estoque`.
- O arquivo de exemplos usa `CURRENT_USER` na auditoria: é o usuário **do banco** que executou o comando, e não o usuário da aplicação.

## Como executar

**Pelo pgAdmin:**

1. Conecte-se ao banco `postgres`, abra a Query Tool e execute **um comando por vez** de `sql/00-criar-bancos.sql`.
2. Conecte-se ao banco de cada script (`aula_triggers`, `lista_triggers`, `ecommerce_triggers`, `prova_triggers`) e execute o arquivo correspondente. No pgAdmin, executar o arquivo inteiro mostra apenas o resultado do último `SELECT`; para ver cada consulta, selecione o trecho e execute separadamente.

**Pelo psql:**

```bash
psql -U postgres -f sql/00-criar-bancos.sql
psql -U postgres -d aula_triggers      -f sql/01-exemplos-dos-slides.sql
psql -U postgres -d lista_triggers     -f sql/02-lista-exercicios.sql
psql -U postgres -d ecommerce_triggers -f sql/03-atividade-aaps-ecommerce.sql
psql -U postgres -d prova_triggers     -f sql/04-prova-etapa2.sql
```

Os scripts `01` a `04` apagam e recriam suas tabelas, então podem ser repetidos. Os arquivos de `resolucao/` não apagam nada: devem ser executados em um banco novo e vazio.
