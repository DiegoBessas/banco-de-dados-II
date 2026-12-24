# Aula 02 — Funções em PL/pgSQL

Segunda aula da disciplina de **Banco de Dados II**. Até aqui os comandos SQL eram escritos e executados um a um. Nesta aula a lógica passa a ficar **guardada no banco**, em **funções** escritas em **PL/pgSQL** (a linguagem procedural do PostgreSQL): blocos reutilizáveis que recebem parâmetros, usam variáveis, decidem com `IF`/`CASE`, repetem com `FOR`, alteram tabelas e devolvem um valor, uma tabela ou nada. A aula traz 8 exercícios sobre uma tabela de produtos, uma **atividade avaliativa** de 6 funções e uma **lista de 6 exercícios de `IF`**.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | PostgreSQL (testado na versão 16.15) |
| Ferramenta | pgAdmin (Query Tool) ou psql |
| Material de origem | Slides (8 páginas), enunciado da atividade avaliativa (1 página), enunciado da lista de `IF` (1 página) e três arquivos SQL feitos na aula |

## Conteúdo desta pasta

```
aula-02-funcoes-plpgsql/
├── README.md
├── material/
│   ├── slides-aula-02-funcoes.pdf                       # slides da aula (original, sem alterações)
│   ├── enunciado-atividade-avaliativa-funcoes.pdf       # 6 funções (original, sem alterações)
│   ├── enunciado-lista-if.pdf                           # 6 exercícios de IF (original, sem alterações)
│   └── errata-slides.md                                 # exemplos dos slides que não executam, com a correção
├── resolucao/                                           # arquivos feitos na aula, já corrigidos
│   ├── exercicios_aula_funcoes.sql                      # 8 exercícios dos slides (já estava correto)
│   ├── atividade_avaliativa_funcoes_plpgsql.sql
│   └── lista_exercicios_if_plpgsql.sql
├── resolucao-original/                                  # os mesmos arquivos, como foram feitos na aula
└── sql/                                                 # scripts executáveis, numerados
    ├── 00-criar-bancos.sql                              # cria os 3 bancos da aula
    ├── 01-exemplos-dos-slides.sql                       # somar, saudacao, TABLE, VOID, IF, CASE e FOR
    ├── 02-exercicios-aula-funcoes.sql                   # os 8 exercícios dos slides
    ├── 03-atividade-avaliativa-funcoes.sql              # atividade avaliativa (6 funções)
    └── 04-lista-exercicios-if.sql                       # lista de 6 exercícios de IF
```

A pasta `resolucao-original/` guarda, **sem alterações**, os arquivos exatamente como foram feitos na aula, e `resolucao/` guarda a versão **já corrigida**: o que mudou de uma para a outra está em [Correções aplicadas](#correções-aplicadas). A pasta `sql/` traz o mesmo conteúdo em scripts que **rodam do começo ao fim e podem ser repetidos**; o `01-exemplos-dos-slides.sql` é complementar e executa os exemplos dos slides, que citam tabelas e funções sem mostrá-las.

## Conceitos

### Estrutura de uma função

```sql
CREATE OR REPLACE FUNCTION nome_funcao(parametro1 tipo, parametro2 tipo)
RETURNS tipo_retorno AS $$
DECLARE
    variavel tipo := valor_inicial;      -- opcional
BEGIN
    -- comandos
    RETURN valor;
END;
$$ LANGUAGE plpgsql;
```

- `CREATE OR REPLACE` cria a função ou **substitui** uma com a mesma assinatura (nome e tipos dos parâmetros).
- `$$ ... $$` delimita o corpo como um texto único, para o `;` de dentro do corpo não encerrar o comando.
- O **`;` depois de `LANGUAGE plpgsql`** encerra o comando. Sem ele, o próximo `CREATE` "gruda" na função e dá `syntax error`.
- `:=` atribui valor a uma variável; `DECLARE` é opcional.
- A mesma função pode ser escrita na forma abreviada `RETURNS tipo LANGUAGE plpgsql AS $$ ... $$;` (usada na atividade avaliativa e na lista de `IF`).

### Como executar uma função

| Retorno | Como chamar |
|---|---|
| Valor único | `SELECT nome_funcao(parametros);` |
| Tabela (`RETURNS TABLE`) | `SELECT * FROM nome_funcao(parametros);` |
| `VOID` (nada) | `SELECT nome_funcao(parametros);` (devolve uma linha vazia; o efeito está nos dados) |

### Tipos de retorno

| Retorno | Para quê | Exemplo dos slides / exercícios |
|---|---|---|
| `INTEGER`, `NUMERIC`, `TEXT`, `BOOLEAN`... | Um único valor | `somar(2, 3)` devolve 5; `saudacao('Maria')` devolve `Olá, Maria!` |
| `RETURNS TABLE(col tipo, ...)` | Várias linhas e colunas; o corpo usa `RETURN QUERY SELECT ...` | `produtos_por_categoria`, `listar_produtos_estoque_baixo` |
| `VOID` | Só faz alguma coisa (`UPDATE`, `INSERT`...) | `atualizar_status`, `zerar_estoque` |

**Regra do `RETURNS TABLE`:** o tipo de cada coluna declarada precisa ser **igual** ao tipo da coluna devolvida pela consulta. `VARCHAR` no retorno e `TEXT` na tabela dá `structure of query does not match function result type`. As colunas do `RETURNS TABLE` viram variáveis dentro da função, por isso a consulta qualifica as colunas com o apelido da tabela (`p.id`, `p.nome`), para não haver ambiguidade.

### Controle de fluxo

- **`IF ... ELSIF ... ELSE ... END IF`**: decide entre caminhos (`classificar_nota`).
- **`CASE WHEN ... THEN ... END`**: escolha entre várias faixas, como expressão (`nota_mensagem`).
- **`FOR i IN 1..n LOOP ... END LOOP`**: repetição com contador (`contar_pares`).

### Boas práticas (dos slides)

Nomear funções com verbos (`calcular_`, `atualizar_`, `obter_`); documentar com comentários; **testar com `SELECT` antes de usar**; evitar lógica muito complexa em uma função só e dividi-la em funções menores.

### Pegadinha: erros que só aparecem ao executar

O PL/pgSQL **não confere** o corpo da função na hora de criar: o `CREATE FUNCTION` passa mesmo com um nome de coluna, tabela ou variável errado, e o erro só aparece quando a função é **chamada**. Por isso a regra "testar com `SELECT` antes de usar" vale para todas.

## Atividades práticas

Os resultados abaixo foram gerados executando os scripts da pasta `sql/` em um PostgreSQL 16.15.

### Exemplos dos slides (`sql/01-exemplos-dos-slides.sql`, banco `aula_funcoes`)

| Chamada | Resultado |
|---|---|
| `somar(2, 3)` | 5 |
| `saudacao('Maria')` | Olá, Maria! |
| `dobro_valor(5)` | 10 |
| `produtos_por_categoria(1)` | Teclado, Mouse e Monitor |
| `produtos_acima_do_preco(1000)` | Notebook (3500,00) |
| `listar_produtos_estoque_baixo()` | Monitor (5) e Notebook (3) |
| `atualizar_status(1, 'fechado')` | o pedido 1 passa a `fechado` |
| `classificar_nota(7.5)` / `(5)` / `(3)` | Aprovado / Recuperação / Reprovado |
| `nota_mensagem(9.5)` / `(7)` / `(5)` / `(2)` | Excelente / Bom / Regular / Insuficiente |
| `contar_pares(10)` | 5 |

Os slides **não rodam exatamente como estão**: quatro exemplos dependem de tabelas ou funções que nunca são criadas, e um declara tipos incompatíveis. Tudo está na [errata](material/errata-slides.md).

### Os 8 exercícios dos slides (`sql/02-exercicios-aula-funcoes.sql`, banco `exercicios_funcoes`)

Tabela `produtos` com Teclado (100,00 · 15), Mouse (50,00 · 30), Monitor (900,00 · 5) e Notebook (3.500,00 · 3).

| # | Função | Tipo | Resultado |
|---|---|---|---|
| 1 | `dobrar_valor(n)` | retorno único | `dobrar_valor(5)` = 10 |
| 2 | `boas_vindas(nome)` | texto | `Olá, Diego! Seja bem-vindo(a)!` |
| 3 | `converter_reais_para_dolar(valor)` | variável interna `taxa := 5.0` | `(50)` = 10 |
| 4 | `zerar_estoque(id_produto)` | `VOID` | o estoque do Mouse (id 2) vai a 0 |
| 5 | `avaliar_estoque(id_produto)` | `IF` | `(3)`: Monitor tem estoque 5 → `Estoque Baixo` (a regra é "maior que 5" para OK) |
| 6 | `listar_produtos_estoque_baixo()` | `RETURNS TABLE` | Monitor (5), Notebook (3) e, depois do exercício 4, Mouse (0) |
| 7 | `reajustar_preco(porcentagem)` | `VOID` | `(10)` aumenta todos os preços em 10% |
| 8 | `calcular_preco_total()` | `VOID` | `preco_total = preco × estoque` |

Estado final da tabela depois dos 8 exercícios (a **ordem** importa, porque os exercícios 4, 7 e 8 alteram os dados):

| id | nome | preco | estoque | preco_total |
|---|---|---|---|---|
| 1 | Teclado | 110 | 15 | 1.650 |
| 2 | Mouse | 55 | 0 | 0 |
| 3 | Monitor | 990 | 5 | 4.950 |
| 4 | Notebook | 3.850 | 3 | 11.550 |

### Atividade avaliativa (`sql/03-atividade-avaliativa-funcoes.sql`, banco `atividade_funcoes`)

| # | Função | Teste | Resultado |
|---|---|---|---|
| 1 | `media(a, b)` (resolvido no enunciado) | `media(8, 6)` | 7 |
| 2 | `quadrado(n)` | `quadrado(4)` | 16 |
| 3 | `celsius_para_fahrenheit(c)` (F = C × 1,8 + 32) | `(100)` | 212 |
| 4 | `maiusculas(txt)` | `maiusculas('banco de dados')` | `BANCO DE DADOS` |
| 5 | `primeiro_nome(nome)` (com `split_part`) | `primeiro_nome('Diego Bessas Silva')` | `Diego` |
| 6 | `tamanho_texto(txt)` (número de caracteres) | `tamanho_texto('PostgreSQL')` | 10 |

### Lista de exercícios de `IF` (`sql/04-lista-exercicios-if.sql`, banco `atividade_funcoes`)

| # | Função | Regra | Teste | Resultado |
|---|---|---|---|---|
| 1 | `par_ou_impar(n)` (resolvido) | resto da divisão por 2 | `(7)` | `impar` |
| 2 | `maior_idade(idade)` | idade ≥ 18 | `(18)` | `true` |
| 3 | `classificar_temp(t)` | abaixo de 15, até 25, acima | `(30)` | `quente` |
| 4 | `mais_de_uma_palavra(txt)` | contém espaço | `('Nova Serrana')` | `true` |
| 5 | `avaliar_nota(n)` | abaixo de 6, até 8, acima | `(9)` | `excelente` |
| 6 | `validar_senha(senha)` | 6 ou mais caracteres | `('abc123')` | `true` |

## Correções aplicadas

### `resolucao/atividade_avaliativa_funcoes_plpgsql.sql`

Executado como estava, o arquivo criava apenas **4 das 6 funções**:

| Item | Problema no arquivo original | Correção |
|---|---|---|
| 4 | `maiusculas(txt text)` fazia `resultado := upper (text);`: `text` é o nome do **tipo**, e não a variável. Criava sem erro, mas ao chamar dava `ERROR: column "text" does not exist` | `upper (txt)` |
| 5 | Faltava o `;` depois do `$$` de `primeiro_nome`. O `CREATE FUNCTION` seguinte "grudava" nele, e **as funções 5 e 6 não eram criadas** (`syntax error at or near "create"`) | `$$;` |
| 6 | `tamanho_texto (texto text) returns text` com `length (text)`: o parâmetro tinha outro nome (`texto`, e o enunciado pede `txt`), o retorno era `text` (o enunciado pede o **número** de caracteres) e `length (text)` repetia o erro do item 4 | `tamanho_texto (txt text) returns integer`, com `length (txt)` |
| — | O arquivo só definia as funções, sem nenhuma chamada | Bloco `TESTES` ao final, com um `SELECT` por função e o resultado esperado |

Os itens 1, 2 e 3 já estavam corretos.

### `resolucao/lista_exercicios_if_plpgsql.sql`

Executado como estava, o arquivo criava apenas **1 das 6 funções** (`par_ou_impar`):

| Item | Problema no arquivo original | Correção |
|---|---|---|
| 2 a 6 | Faltava o `;` depois do `$$` em **cinco** das seis funções: todos os `CREATE FUNCTION` desses itens ficavam colados em um único comando, que dava erro de sintaxe | `$$;` em todas |
| 3 | `classificar_temp` devolvia `'Frio'`, `'Agradável'` e `'Quente'`; o enunciado pede `'frio'`, `'agradavel'` e `'quente'` | Textos conforme o enunciado (as faixas 15 e 25 foram mantidas, pois o enunciado não as define) |
| 5 | `avaliar_nota` devolvia `'Reprovado'`, `'Regular'` e `'Aprovado'`; o enunciado pede `'reprovado'`, `'regular'` ou `'excelente'` | Textos conforme o enunciado (os cortes 6 e 8 foram mantidos) |
| — | Sem chamadas de teste | Bloco `TESTES` ao final |

### `resolucao/exercicios_aula_funcoes.sql`

**Sem alterações.** As 8 funções estavam corretas: o arquivo executa do começo ao fim e todos os resultados batem com o enunciado. O único cuidado é a ordem de execução, já explicado acima.

### Pasta `sql/`

| Arquivo | Diferença para `resolucao/` |
|---|---|
| `02-exercicios-aula-funcoes.sql` | Um `DROP TABLE IF EXISTS` no início, para repetir o script |
| `01-exemplos-dos-slides.sql` | Complementar (não existe em `resolucao/`): tabelas e funções que os slides citam e não mostram, com `produtos_por_categoria` corrigida |

## Como executar

**Pelo pgAdmin**

1. Conecte-se ao banco `postgres`, abra a Query Tool e execute o `sql/00-criar-bancos.sql` **um comando por vez** (selecione cada `create database` e pressione F5).
2. Para cada script, conecte-se ao banco indicado no cabeçalho dele (`aula_funcoes`, `exercicios_funcoes` ou `atividade_funcoes`), abra o arquivo na Query Tool e execute tudo (F5). Para ver o resultado de cada `SELECT`, execute-o sozinho.
3. Para ver as funções criadas: em **Schemas > public > Functions** (clique com o botão direito em *Functions* e depois em *Refresh*).

**Pelo psql**

```bash
psql -U postgres -f sql/00-criar-bancos.sql
psql -U postgres -d aula_funcoes        -f sql/01-exemplos-dos-slides.sql
psql -U postgres -d exercicios_funcoes  -f sql/02-exercicios-aula-funcoes.sql
psql -U postgres -d atividade_funcoes   -f sql/03-atividade-avaliativa-funcoes.sql
psql -U postgres -d atividade_funcoes   -f sql/04-lista-exercicios-if.sql
```

Para listar as funções de um banco: `\df` no psql, ou `SELECT proname, pg_get_function_arguments(oid) FROM pg_proc WHERE pronamespace = 'public'::regnamespace;`.
