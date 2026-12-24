# Errata dos slides — Aula 02 (Funções em PL/pgSQL)

Os slides do professor (`slides-aula-02-funcoes.pdf`) e os enunciados (`enunciado-atividade-avaliativa-funcoes.pdf` e `enunciado-lista-if.pdf`) foram mantidos **sem alterações**. Este arquivo lista o que não executa como está no PostgreSQL 16 (testado na versão 16.15) e traz a versão corrigida. Os scripts de [`../sql/`](../sql/) já usam o código corrigido. Os números são as páginas do PDF.

## Slides

| Página | Exemplo no slide | Problema | Correção |
|---|---|---|---|
| 3 | `produtos_por_categoria(cat_id)` usa `FROM produtos p WHERE p.categoria_id = cat_id` | A tabela de apoio do próprio slide (página 7) **não tem a coluna `categoria_id`**: `ERROR: column p.categoria_id does not exist` | Tabela com a coluna `categoria_id` (e uma tabela `categorias`), em `../sql/01-exemplos-dos-slides.sql` |
| 3 | O mesmo exemplo: `RETURNS TABLE(id INTEGER, nome VARCHAR, preco NUMERIC)` | Mesmo com a coluna criada, a tabela do slide declara `nome` como `TEXT`, e o `RETURNS TABLE` pede `VARCHAR`: `ERROR: structure of query does not match function result type` (`Returned type text does not match expected type character varying in column 2`) | `RETURNS TABLE(id INTEGER, nome TEXT, preco NUMERIC)` (o tipo do retorno deve ser **igual** ao da coluna) |
| 4 | `atualizar_status(id_pedido, novo_status)` faz `UPDATE pedidos ...` | A tabela `pedidos` não é criada em nenhum slide: `ERROR: relation "pedidos" does not exist` (só aparece ao **executar** a função; o `CREATE FUNCTION` passa) | Tabela `pedidos` criada em `../sql/01-exemplos-dos-slides.sql` |
| 2 | `SELECT dobro_valor(5);` e `SELECT * FROM produtos_acima_do_preco(1000);` | As duas funções são citadas, mas **o código delas não aparece** em nenhum slide: `ERROR: function dobro_valor(integer) does not exist`. (O exercício 1 da página 7 chama a função de `dobrar_valor`, e não `dobro_valor`) | Criadas em `../sql/01-exemplos-dos-slides.sql` |
| 1, 6 | Estrutura básica: `RETURNS tipo_retorno AS $$ ... $$ LANGUAGE plpgsql;` | Sem erro. Vale lembrar que o `;` **depois do `LANGUAGE plpgsql`** é o que termina o comando; sem ele, o script seguinte "gruda" na função (ver a seção abaixo) | — |
| 7 | Tabela de apoio com a coluna `preco_total NUMERIC` | Sem erro. O `INSERT` não informa `preco_total`, então a coluna começa **nula** até o exercício 8 (`calcular_preco_total`) preenchê-la | — |

## Atividades (enunciados)

| Atividade | Item | Problema no enunciado | Como foi tratado |
|---|---|---|---|
| Atividade avaliativa | 2 | Pede `quadrado(n integer)`; a função feita na aula usa `numeric` | Mantido `numeric`, que aceita inteiros e decimais (`quadrado(4)` devolve 16) |
| Atividade avaliativa | 5 | Pede `primeiro_nome(nome_completo text)`; o arquivo usa o nome de parâmetro `nome` | Só o nome do parâmetro difere; a chamada não muda |
| Lista de IF | 3 | Pede os textos `'frio'`, `'agradavel'` e `'quente'` **sem dizer as faixas de temperatura** | Faixas usadas na aula mantidas (abaixo de 15, até 25, acima); textos ajustados ao enunciado |
| Lista de IF | 5 | Pede `'reprovado'`, `'regular'` ou `'excelente'` **sem dizer as notas de corte** | Cortes usados na aula mantidos (abaixo de 6, até 8, acima); textos ajustados ao enunciado |

## Por que um script de funções "falha em silêncio" sem o `;`

Cada função termina em `$$ LANGUAGE plpgsql;` (ou em `$$;` na forma abreviada). O PostgreSQL só considera o comando encerrado no `;`. Se ele faltar, o `CREATE FUNCTION` seguinte vira **parte do mesmo comando** e dá `syntax error at or near "create"`. Quando se executa uma função de cada vez (selecionando o texto), tudo parece funcionar; ao executar o arquivo inteiro, as funções sem `;` não são criadas. Foi o que aconteceu nos arquivos originais desta aula (ver README).

## Versão corrigida

```sql
-- Página 3: o tipo do RETURNS TABLE tem de ser o mesmo da coluna
CREATE OR REPLACE FUNCTION produtos_por_categoria(cat_id INTEGER)
RETURNS TABLE(id INTEGER, nome TEXT, preco NUMERIC) AS $$
BEGIN
 RETURN QUERY
 SELECT p.id, p.nome, p.preco
 FROM produtos p
 WHERE p.categoria_id = cat_id;      -- exige a coluna categoria_id na tabela
END;
$$ LANGUAGE plpgsql;
```
