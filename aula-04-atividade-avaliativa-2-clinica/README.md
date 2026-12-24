# Aula 04 — Atividade avaliativa 2: normalização de uma planilha (clínica)

Quarta aula da disciplina de **Banco de Dados II**: uma **atividade avaliativa em grupo** de **normalização**. O grupo recebe uma planilha de Excel "bagunçada" (a de uma clínica de exames), identifica os problemas de estrutura, leva os dados até a **3ª Forma Normal (3FN)**, desenha o diagrama, cria o banco no PostgreSQL, insere os dados à mão e entrega ao gestor um usuário de leitura e quatro funções de apoio à decisão. A pasta também guarda a **prova da 1ª etapa** (cursos, instrutores e matrículas), que ficou junto desta aula no material de origem.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | PostgreSQL (testado na versão 16.15) |
| Ferramentas | pgAdmin ou psql; Excel para a normalização inicial |
| Material de origem | Enunciado (.docx), planilha não normalizada (30 atendimentos), planilha com a normalização feita pelo grupo, `clinica_bd2.sql` e `prova1.sql` |
| Trabalho | Em grupo (a atividade da clínica); individual (a prova) |

## Conteúdo desta pasta

```
aula-04-atividade-avaliativa-2-clinica/
├── README.md
├── material/
│   ├── enunciado-atividade-clinica.docx          # enunciado da atividade em grupo (original)
│   └── dados-nao-normalizados-clinica.xlsx       # a planilha recebida: 30 linhas, uma por atendimento
├── diagrama/
│   ├── modelo-er-clinica.png                     # diagrama entidade-relacionamento do modelo normalizado
│   └── modelo-er-clinica.mmd                     # o mesmo diagrama em texto (Mermaid), editável
├── resolucao/                                    # arquivos feitos na aula, com correções pontuais
│   ├── clinica_bd2.sql                           # DDL, inserts e as 4 funções (1 função corrigida)
│   ├── prova1.sql                                # prova da 1ª etapa (usuário com senha de demonstração)
│   └── normalizacao-no-excel.xlsx                # planilha do grupo com as tabelas separadas (original)
├── resolucao-original/                           # os arquivos como foram feitos na aula, sem alterações
│   ├── clinica_bd2.sql
│   └── prova1.sql
└── sql/                                          # a mesma resolução dividida em passos, que rodam em ordem
    ├── 00-criar-bancos.sql                       # cria clinica_bd2 e prova_cursos
    ├── 01-clinica-tabelas.sql                    # DDL das 5 tabelas
    ├── 02-clinica-dados.sql                      # cadastros e 3 atendimentos inseridos pelo grupo
    ├── 03-clinica-funcoes.sql                    # as 4 funções do gestor
    ├── 04-clinica-gestor.sql                     # usuário do gestor com permissão de leitura (acréscimo)
    ├── 05-clinica-carga-completa.sql             # os outros 27 atendimentos da planilha (acréscimo)
    ├── 06-clinica-testes.sql                     # retorno das funções e teste das permissões
    └── 07-prova-cursos.sql                       # prova da 1ª etapa, repetível
```

Os arquivos que o grupo entregou estão **sem alterações** em `resolucao-original/`. Em `resolucao/` ficam as versões com as correções listadas em [Correções aplicadas](#correções-aplicadas). Os scripts `04` e `05` e a pasta `diagrama/` são **acréscimos deste repositório** (o enunciado pede o usuário do gestor e o diagrama, mas o arquivo `.sql` do grupo não tinha o primeiro); estão identificados nos comentários de cada arquivo.

## O problema: a planilha

`material/dados-nao-normalizados-clinica.xlsx` tem **30 linhas, uma por atendimento**, com 12 colunas:

```
AtendimentoID | Data | PacienteNome | PacienteTelefone | Cidade | Medico |
Exame1 | Resultado1 | Preco1 | Exame2 | Resultado2 | Preco2
```

O que está errado nessa estrutura:

| Problema | Onde aparece | Forma normal violada |
|---|---|---|
| **Grupo repetido** em colunas: `Exame1/Resultado1/Preco1` e `Exame2/Resultado2/Preco2` | Um atendimento com 3 exames exigiria novas colunas; consultar "todos os resultados de Glicose" exige olhar as duas | 1FN (valores atômicos, sem grupos repetidos) |
| **Redundância**: nome, telefone e cidade do paciente se repetem a cada atendimento; o nome do médico também | Corrigir o telefone de um paciente exige mexer em várias linhas | 2FN/3FN |
| **Dependências transitivas**: a cidade depende do paciente, não do atendimento | `Cidade` está na linha do atendimento | 3FN |
| **Dado do catálogo misturado com o do atendimento**: o nome do exame é repetido por extenso a cada linha | `Exame1`, `Exame2` | 3FN |

Números da planilha: 30 atendimentos, **60 exames** (sempre 2 por atendimento, nunca o mesmo exame duas vezes no mesmo atendimento), 4 médicos, 5 tipos de exame (Glicose, Hemograma, Colesterol, Raio-X, Ultrassom), 5 cidades, atendimentos de 05/01/2025 a 16/07/2025, e um total de **R$ 14.951,00** em exames. Resultados: 36 "Normal" e 24 "Alterado".

## O modelo normalizado (3FN)

![Diagrama entidade-relacionamento da clínica](diagrama/modelo-er-clinica.png)

| Tabela | Chave primária | Chaves estrangeiras | O que guarda |
|---|---|---|---|
| `paciente` | `paciente_id` | — | nome, telefone e cidade de cada paciente |
| `medico` | `medico_id` | — | nome de cada médico |
| `tipo_exame` | `tipo_exame_id` | — | o catálogo de exames (nome e valor de referência) |
| `atendimento` | `atendimento_id` | `paciente_id`, `medico_id` | a data e quem atendeu quem |
| `exame` | `exame_id` | `atendimento_id`, `tipo_exame_id` | cada exame realizado: resultado e preço **cobrado** |

### Decisões de modelagem

- **`exame` é a tabela que resolve o grupo repetido.** As colunas `Exame1` e `Exame2` viram **duas linhas** em `exame`, ligadas ao mesmo atendimento. A relação entre `atendimento` e `tipo_exame` é *muitos para muitos* (um atendimento tem vários exames, um tipo de exame aparece em vários atendimentos), e `exame` é a **tabela associativa**, que ainda carrega os atributos da relação: `resultado` e `preco`.
- **`preco` fica em `exame`, não só em `tipo_exame`.** Na planilha, o preço de um mesmo exame **varia de um atendimento para outro** (a Glicose aparece de R$ 86 a R$ 341; o Raio-X, de R$ 119 a R$ 393). Se o preço morasse só no catálogo, os totais das funções do gestor não bateriam com a planilha. Por isso `tipo_exame.valor` é tratado como um valor de referência do catálogo, e o que foi cobrado em cada exame fica em `exame.preco`.
- **Cidade fica em `paciente`**, porque é uma característica do paciente (3FN: não depende do atendimento).
- **Chaves artificiais (`SERIAL`)** em todas as tabelas, já que nomes e telefones não são identificadores confiáveis (veja a seção seguinte).
- **O resultado de um exame fica em `exame`**, porque pertence ao exame feito naquele atendimento, e não ao tipo do exame.

### O que a planilha deixa em aberto: o mesmo nome, vários telefones e cidades

Nos 30 atendimentos aparecem só **5 nomes** de pacientes, mas com **9 telefones** e as **5 cidades** combinados de várias maneiras. Por exemplo, "Ana Souza" aparece com 7 combinações diferentes de telefone e cidade ao longo das linhas, e o telefone `31999990001` aparece ligado aos cinco nomes. Isso significa que a planilha, como foi entregue, **não permite saber** se são 5 pessoas com dados de contato inconsistentes ou muitas pessoas diferentes com o mesmo nome.

O grupo tratou **cada nome como um paciente** (5 pacientes) e guardou **um** telefone e **uma** cidade para cada um (os da primeira linha em que o nome aparece: por exemplo, Carlos Lima em Contagem). É uma decisão razoável para a atividade, mas tem uma consequência que vale registrar: as funções `clientes_por_cidade` e `valor_total_por_cidade` usam a cidade do cadastro do paciente, e **não** a cidade da linha de cada atendimento. Por isso, no banco normalizado, "Betim" (que aparece 5 vezes na planilha) **não existe** como cidade, e os totais por cidade diferem dos que se obteria agrupando a coluna `Cidade` da planilha original.

Em um sistema real, o caminho seria identificar o paciente por um documento (CPF) e guardar o telefone e o endereço de forma que o histórico não se perca.

## Conceitos

### Formas normais, em uma linha cada

| Forma | Regra | Como se aplicou aqui |
|---|---|---|
| **1FN** | Cada campo tem um valor só, e não há grupos repetidos | `Exame1/Exame2` viraram linhas de `exame` |
| **2FN** | Todo atributo depende da chave **inteira** (só importa com chave composta) | Com chave artificial em cada tabela, atributos de paciente e médico saem da linha do atendimento |
| **3FN** | Nenhum atributo depende de outro atributo que não seja a chave (sem dependência transitiva) | A cidade depende do paciente, não do atendimento; o nome do exame depende do tipo de exame |

### Funções que devolvem tabelas (`RETURNS TABLE`) e a ambiguidade de nomes

Uma função `RETURNS TABLE(cidade VARCHAR, quantidade INT)` cria, dentro do corpo, **variáveis** chamadas `cidade` e `quantidade`. Se a consulta do corpo também usa uma coluna chamada `cidade`, o PostgreSQL não sabe a qual das duas você se refere e para com `column reference "cidade" is ambiguous`. A solução é **qualificar a coluna com o apelido da tabela** (`p.cidade`). É a correção feita em `clientes_por_cidade()`.

### Permissão de leitura para o gestor

`GRANT SELECT` nas tabelas dá leitura (e só leitura). As funções criadas aqui são `SECURITY INVOKER` (o padrão): rodam com as permissões de **quem chama**. Por isso o gestor precisa do `SELECT` nas tabelas para que as funções funcionem para ele.

## Atividades práticas

### As 4 funções do gestor (`sql/03-clinica-funcoes.sql`) com a planilha inteira carregada

Resultados reais, após executar os scripts 01 a 05 (30 atendimentos, 60 exames):

**1. Clientes por cidade** — `select * from clientes_por_cidade()`

| cidade | quantidade |
|---|---|
| Belo Horizonte | 2 |
| Contagem | 1 |
| Divinópolis | 1 |
| Nova Serrana | 1 |

**2. Valor total por exame** — `select * from valor_total_por_exame()`

| exame | total |
|---|---|
| Colesterol | 3338,00 |
| Glicose | 2435,00 |
| Hemograma | 1849,00 |
| Raio-X | 4254,00 |
| Ultrassom | 3075,00 |

**3. Valor total por cidade** — `select * from valor_total_por_cidade()`

| cidade | total |
|---|---|
| Belo Horizonte | 5263,00 |
| Contagem | 3478,00 |
| Divinópolis | 3205,00 |
| Nova Serrana | 3005,00 |

**4. Resultado por atendimento** — `select * from resultado_por_atendimento(1)` devolve Glicose/Alterado e Hemograma/Normal; para o atendimento 8, Colesterol/Alterado e Raio-X/Alterado.

Conferência: as somas das funções 2 e 3 (e a da tabela `exame`) são **R$ 14.951,00**, igual à soma das colunas de preço da planilha.

### Carga completa (`sql/05-clinica-carga-completa.sql`) — acréscimo

O arquivo do grupo inseriu **3 dos 30 atendimentos** (e os 6 exames deles). O script 05 carrega os 27 restantes a partir da própria planilha: os dados entram em uma tabela temporária com o formato original e são "desmontados" nas tabelas normalizadas por `INSERT ... SELECT`, com `CROSS JOIN LATERAL (VALUES ...)` transformando `Exame1`/`Exame2` em duas linhas. No final, uma consulta compara contagens e totais: **30 atendimentos, 60 exames, R$ 14.951,00** nos dois lados. O enunciado pede inserção manual, que o grupo fez para os cadastros e os três primeiros atendimentos; este script serve para testar as funções com o conjunto inteiro.

### Permissões do gestor (`sql/04-clinica-gestor.sql` e `06-clinica-testes.sql`)

Resultado do teste com `SET ROLE gestor_clinica`:

| Comando | Resultado |
|---|---|
| As 4 funções | permitido |
| `select * from paciente` | permitido |
| `insert into paciente ...` | negado (`permission denied for table paciente`) |
| `update exame set preco = 0` | negado |
| `delete from atendimento` | negado |

### Prova da 1ª etapa (`sql/07-prova-cursos.sql`)

Banco `prova_cursos`: `instrutores`, `cursos` (com `instrutor_id`) e `matriculas` (com `curso_id`), com três funções (`total_arrecadado_curso`, `verificar_vagas`, `cursos_acima_preco`), um índice em `matriculas(curso_id)` com `EXPLAIN ANALYZE`, e o usuário `analista_curso` com `SELECT` em `cursos` e `matriculas`. O enunciado da prova não estava no material; o arquivo é a resolução feita na aula. Resultados: `total_arrecadado_curso(4)` = 1200,00; `verificar_vagas(1)` = "Vagas Disponíveis"; `cursos_acima_preco(700)` = Marketing Digital Avançado (899,50) e Gestão Financeira Empresarial (1200,00). Com 5 linhas, o PostgreSQL continua usando *Seq Scan* mesmo com o índice: em tabelas minúsculas, ler a tabela inteira custa menos do que consultar o índice.

## Correções aplicadas

### `resolucao/clinica_bd2.sql`

| Problema no original | Correção |
|---|---|
| `clientes_por_cidade()` falhava com `column reference "cidade" is ambiguous` (nome da coluna igual ao da coluna de saída), e `COUNT(*)` devolve `bigint` enquanto a coluna foi declarada `INT` | `SELECT p.cidade, COUNT(*)::INT FROM Paciente p GROUP BY p.cidade` |

As outras três funções já estavam corretas, e o DDL e os inserts do grupo foram mantidos como estavam. **Faltavam**, e foram tratados à parte (`sql/04` e `sql/05`): o usuário do gestor e os 27 atendimentos restantes.

### `resolucao/prova1.sql`

| Item | Ajuste |
|---|---|
| `create user analista_curso with password '123'` | Senha de demonstração (`senha_demo_analista_curso`, só para laboratório) e criação só se o usuário ainda não existir |
| `select cursos_acima_preco(700)` | `select * from cursos_acima_preco(700)`, que devolve cada coluna separada em vez de uma linha composta (ajuste de apresentação; o original também executava) |

### Planilha do grupo (`resolucao/normalizacao-no-excel.xlsx`)

Guardada **sem alterações**. Ela mostra as tabelas separadas no Excel, com a coluna de resultado ainda como `#N/A` na aba de atendimentos (o resultado só ficou completo no `.sql`). Os dados dos pacientes, médicos, exames e atendimentos nela batem com a planilha original.

## Como executar

**Pelo pgAdmin:**

1. Conecte-se ao banco `postgres`, abra a Query Tool e execute **um comando por vez** de `sql/00-criar-bancos.sql` (o `CREATE DATABASE` não roda junto com outros comandos).
2. Conecte-se ao banco `clinica_bd2` e execute, em ordem, os arquivos `01` a `06`.
3. Para a prova, conecte-se a `prova_cursos` e execute `07-prova-cursos.sql`.

**Pelo psql:**

```bash
psql -U postgres -f sql/00-criar-bancos.sql
for f in 01-clinica-tabelas 02-clinica-dados 03-clinica-funcoes 04-clinica-gestor 05-clinica-carga-completa 06-clinica-testes; do
  psql -U postgres -d clinica_bd2 -f sql/$f.sql
done
psql -U postgres -d prova_cursos -f sql/07-prova-cursos.sql
```

Os scripts `01` a `07` podem ser repetidos: recriam as tabelas e os dados. Os usuários criados (`gestor_clinica`, `analista_curso`) são do servidor inteiro e usam senhas de demonstração, apenas para laboratório local; nenhuma senha real deve ser colocada no repositório.
