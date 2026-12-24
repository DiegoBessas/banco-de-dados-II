# Aula 06 — NoSQL e MongoDB

Sexta aula da disciplina de **Banco de Dados II**, que muda de paradigma: sai o modelo relacional do PostgreSQL e entram os **bancos não relacionais (NoSQL)**, com foco no **MongoDB**, um banco orientado a **documentos** (JSON/BSON). A pasta reúne os slides, os exercícios de operadores de comparação e lógicos, uma lista de 20 exercícios de inserção, consulta e exclusão, um CRUD em Python com `pymongo`, gabaritos de referência dos dois projetos propostos nos slides (e-commerce e gestão financeira) e a apresentação do projeto em grupo QRCode, que usa MongoDB em produção.

## Contexto

| Item | Detalhe |
|---|---|
| Disciplina | Banco de Dados II |
| Instituição | FANS — Faculdade de Nova Serrana |
| Período | 3º período |
| Professor | Saulo Morais |
| SGBD | MongoDB (`mongosh`, Compass ou Atlas); Python 3 com `pymongo` |
| Material de origem | Slides (21 páginas), lista de exercícios (.docx/.pdf), 3 arquivos de exercícios `.js`/`.txt`, um CRUD em Python e a apresentação do projeto QRCode |

> **Importante: o que foi e o que não foi executado.** O MongoDB **não está instalado** no ambiente em que este repositório foi preparado, então nenhum script foi executado em um servidor MongoDB real. Os scripts `.js` e o CRUD em Python foram executados em um **simulador** (`mongomock`, que reproduz grande parte da API do MongoDB, mas não é o MongoDB), e os resultados mostrados abaixo vêm dessa execução. Antes de entregar um trabalho, rode os scripts no seu `mongosh` ou no Compass. O simulador não implementa tudo (por exemplo, o operador `$round`), e esses casos estão sinalizados.

## Conteúdo desta pasta

```
aula-06-nosql-mongodb/
├── README.md
├── material/
│   ├── slides-nosql.pdf                              # slides do professor (original, sem alterações)
│   ├── enunciado-lista-exercicios-mongodb.pdf        # lista de 20 exercícios (original, sem respostas)
│   ├── qrcode-da-nota-fiscal-ao-insight.pdf          # apresentação técnica do projeto em grupo QRCode (MongoDB em produção)
│   └── errata-slides.md                              # pontos dos slides que pedem um complemento
├── resolucao/                                        # arquivos feitos na aula, já corrigidos
│   ├── exercicios-comparacao.js                      # operadores de comparação (6 exercícios)
│   ├── exercicios-operadores.js                      # operadores lógicos (6 exercícios)
│   ├── lista-exercicios-mongodb.js                   # lista de 20 exercícios, respostas reunidas em um script
│   └── crud_mongo/                                   # CRUD de alunos em Python + pymongo
│       ├── banco.py
│       ├── main.py
│       ├── requirements.txt
│       ├── .env.example                              # modelo do arquivo .env (sem dados reais)
│       └── .gitignore
├── resolucao-original/                               # os arquivos como foram feitos na aula, sem alterações
│   ├── exercicios_comparacao_diego.js
│   ├── exercicios_operadores_diego.js
│   ├── exercicios_operadores_diego.txt               # mesmo conteúdo do .js (muda só uma linha em branco)
│   ├── lista-exercicios-mongodb-com-respostas.docx   # a lista com as respostas escritas no próprio documento
│   └── crud_mongo/                                   # banco.py, main.py, requirements.txt e .gitignore
└── mongosh/                                          # gabaritos de referência (complemento deste repositório)
    ├── 01-ecommerce-incorporado.js                   # e-commerce com relacionamento incorporado
    └── 02-gestao-financeira-referenciado.js          # gestão financeira com relacionamento referenciado
```

`resolucao-original/` guarda **sem alterações** o que foi feito na aula (com o fim de linha do Windows convertido), `resolucao/` guarda a versão **corrigida**, e as mudanças estão em [Correções aplicadas](#correções-aplicadas). A pasta `mongosh/` é um **complemento**: os slides propõem os dois projetos (e-commerce e gestão financeira), mas o material de origem não traz a resolução; os scripts dessa pasta foram escritos para este repositório como **gabarito de referência** e não são trabalho entregue pelo Diego.

O arquivo `.env` real do CRUD **não está no repositório**, de propósito (veja [Segurança](#segurança-o-arquivo-env)).

## Conceitos

### SQL x NoSQL, em uma tabela

| | Relacional (PostgreSQL) | Documentos (MongoDB) |
|---|---|---|
| Banco | database | database |
| Tabela | table | **collection** (coleção) |
| Linha | row | **document** (documento JSON/BSON) |
| Coluna | column | **field** (campo) |
| Esquema | fixo, definido antes (`CREATE TABLE`) | flexível: documentos da mesma coleção podem ter campos diferentes |
| Ligação entre dados | chave estrangeira e `JOIN` | referência (`$lookup`) ou dados **incorporados** no documento |
| Linguagem | SQL | consultas em objetos JSON (`find`, `aggregate`) |

Os quatro tipos de NoSQL apresentados: **chave-valor** (Redis, DynamoDB), **documentos** (MongoDB, CouchDB), **colunar** (Cassandra, HBase) e **grafos** (Neo4j, ArangoDB).

### JSON e os exercícios dos slides

Regras do JSON: chaves entre aspas duplas, **sem comentários**, **sem vírgula depois do último item**. Respostas dos três exercícios de JSON dos slides (todas validadas com um analisador de JSON):

```json
{ "nome": "Carlos", "idade": 30, "ativo": true, "cursos": ["HTML", "CSS", "JavaScript"] }
```
(exercício 1: erros eram a chave `nome` sem aspas e a vírgula depois de `"JavaScript"`)

```json
{ "nome": "Marina", "idade": 21, "matriculado": true, "disciplinas": ["Banco de Dados II", "Redes de Computadores"] }
```
(exercício 2)

```json
{
  "nome": "João da Silva",
  "classificacao": ["Ruim", "Bom", "Ótimo"],
  "endereco": { "cep": "35519-000", "endereco": "Rua A", "numero": 123, "bairro": "Centro", "cidade": "Nova Serrana", "estado": "MG" }
}
```
(exercício 3)

### Comandos básicos do `mongosh`

| Objetivo | Comando |
|---|---|
| Ver bancos / usar ou criar um banco | `show dbs` / `use loja` |
| Inserir um / vários documentos | `db.produtos.insertOne({...})` / `db.produtos.insertMany([{...}, {...}])` |
| Consultar (todos / com filtro / só alguns campos) | `db.produtos.find()` / `find({ preco: { $gt: 50 } })` / `find({}, { nome: 1, _id: 0 })` |
| Atualizar | `updateOne(filtro, { $set: {...} })`, `updateMany(...)`, `replaceOne(filtro, novoDocumento)` |
| Apagar | `deleteOne(filtro)`, `deleteMany(filtro)`, `deleteMany({})` (esvazia), `drop()` (apaga a coleção) |
| Listar coleções | `show collections` |

> Em **arquivos** executados com `mongosh --file`, o comando `use loja` do shell não funciona: escreve-se `use('loja');`. E o resultado de um `find()` solto não é impresso: é preciso `printjson(db.x.find().toArray())` ou `print(...)`. Os scripts desta pasta já fazem isso.

### Operadores

| Tipo | Operadores |
|---|---|
| Comparação | `$eq`, `$ne`, `$gt`, `$gte`, `$lt`, `$lte`, `$in`, `$nin` |
| Lógicos | `$and`, `$or`, `$not`, `$nor` |
| Em array | `{ categoria: { $nin: ["perifericos"] } }` vale para o array inteiro: só devolve documentos em que **nenhum** elemento está na lista |

### Relacionamentos: incorporado x referenciado

| | Incorporado (*embedded*) | Referenciado (*normalized*) |
|---|---|---|
| Ideia | dados aninhados dentro do documento | documentos separados, ligados por um campo (como uma chave estrangeira) |
| Vantagem | leitura mais rápida; tudo que é usado junto vem junto | sem duplicação; bom para dados que mudam com frequência |
| Custo | duplica dados (o pedido guarda uma **cópia** do cliente e dos preços) | exige `$lookup` (o "join" do MongoDB) para juntar |
| Nos exercícios | e-commerce (pedido com cliente e itens dentro) | gestão financeira (`cliente_id` e `fornecedor_id`) |

### Agregação (`aggregate`)

Um *pipeline* de estágios aplicados em sequência: `$match` (filtra), `$group` (agrupa; com `$sum`, `$avg`), `$sort`, `$project`, `$lookup`, `$unwind` e `$count`. Depois de um `$group`, o campo de agrupamento passa a se chamar `_id`; por isso a ordenação por uma chave de grupo usa `_id` (ou `"_id.data"`, quando o `_id` é um objeto).

## Atividades práticas

### Operadores de comparação (`resolucao/exercicios-comparacao.js`)

Banco `exercicios_comparacao`, coleção `produtos` (5 documentos). Resultados no simulador:

| Exercício | Consulta | Resultado |
|---|---|---|
| 2 | `preco > 100` | Teclado Mecânico, Monitor Full HD, Cadeira Gamer, Headset |
| 3 | `estoque <= 10` | Mouse Óptico, Cadeira Gamer |
| 4 | categoria `$nin ["perifericos"]` | Cadeira Gamer |
| 5 | `50 <= preco <= 200` | Mouse Óptico, Cadeira Gamer, Headset |
| 6 | `preco == 150` | Cadeira Gamer |

### Operadores lógicos (`resolucao/exercicios-operadores.js`)

Banco `exercicio_operadores`, coleção `usuarios` (Ana 22 Nova Serrana ativa; Carlos 30 Nova Serrana inativo; Mariana 25 Belo Horizonte ativa; João 28 São Paulo ativo; Fernanda 35 Rio de Janeiro inativa):

| Exercício | Consulta | Resultado |
|---|---|---|
| 2 | idade >= 18 e ativos | Ana, Mariana, João |
| 3 | Nova Serrana **ou** idade < 25 | Ana, Carlos |
| 4 | inativos | Carlos, Fernanda |
| 5 | fora de Nova Serrana **e** idade <= 40 | Mariana, João, Fernanda |
| 6 | idade entre 30 e 50 **e** fora de Nova Serrana **e** ativo | nenhum |
| 6a / 6b (separados, como no original) | idade entre 30 e 50 / fora de Nova Serrana e ativo | Carlos, Fernanda / Mariana, João |

O exercício 6 mostra por que a separação em 6a e 6b muda a resposta: a pergunta é **uma** consulta com as três condições, e com esses dados ninguém atende a todas.

### Lista de 20 exercícios (`resolucao/lista-exercicios-mongodb.js`)

Coleção `alunos`: 4 `insertOne`, 3 `insertMany` (16 alunos no total), 8 consultas com `find` (filtro, projeção e operadores), `deleteOne` e `deleteMany`, e o `drop()` de uma coleção temporária. Resultados:

| Exercício | Resultado |
|---|---|
| 9 (curso Medicina) | 1 documento (Beatriz Souza) |
| 10 (idade > 20) | 5 documentos |
| 11 (cidade Uberaba) | 3 documentos |
| 12 (projeção nome e curso) | 16 documentos, só com `nome` e `curso` |
| 13 (ativo true) | 5 documentos |
| 14 (Engenharia Civil, idade < 25) | 1 documento (Fernanda Lima) |
| 16 a 19 (exclusões) | 1, 1, 5 e **0** apagados. O 19 apaga 0 porque a menor idade cadastrada é 18, e `$lt: 18` não a inclui |
| 20 | a coleção `temporarios` tinha 2 documentos antes do `drop()` e 0 depois |

### CRUD em Python (`resolucao/crud_mongo/`)

Menu com cinco opções (inserir, listar, buscar, atualizar, excluir) sobre a coleção `alunos` do banco `faculdade`, usando `pymongo`. A string de conexão vem da variável de ambiente `MONGO_URL`, lida do arquivo `.env` com `python-dotenv`.

```bash
cd resolucao/crud_mongo
python -m venv .venv
source .venv/bin/activate          # no Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env               # edite o .env se for usar o Atlas
python main.py
```

Testado com o simulador, com um roteiro que cobriu as cinco opções, uma idade inválida, atualização para o mesmo curso, aluno inexistente e opção inválida: todas as mensagens saíram como esperado.

### Gabaritos de referência (`mongosh/`)

Escritos para este repositório; executados no simulador, saíram como previsto:

| Script | O que faz | Resultado conferido |
|---|---|---|
| `01-ecommerce-incorporado.js` | 5 clientes, 10 produtos (estoque 10), 3 pedidos abertos com 3 a 4 itens cada; fecha o último pedido com o objeto `pagamento`; agregações dos slides | Pedido fechado: Carne moída 2 × 36,00 + Pão de forma 2 × 8,50 + Banana 6,90 + Arroz 39,00 = **134,90**; 2 pedidos abertos e 1 fechado; 5 clientes em 5 cidades |
| `02-gestao-financeira-referenciado.js` | `empresa` (1), `usuarios` (3), `clientes` (5), `fornecedores` (5), `contas_receber` (5), `contas_pagar` (7); as 10 consultas do enunciado, com `$lookup` | 2 usuários ativos; 3 contas a receber em aberto e 2 pagas; 3 contas a pagar pagas; contas a pagar em aberto agrupadas por vencimento; Nova Serrana com 2 clientes |

## Correções aplicadas

### `resolucao/exercicios-comparacao.js`

| Problema no original | Correção |
|---|---|
| Faltava selecionar o banco: o enunciado manda criar `exercicios_comparacao` e apagá-lo se já existir | `use('exercicios_comparacao'); db.dropDatabase();` no início |
| **Exercício 2:** o enunciado pede preço **maior que 100** e o original usava `$gt: 50`, que devolvia os 5 produtos em vez de 4 (incluía o Mouse Óptico, de 80) | `$gt: 100` |
| Sem `printjson`/`print`, executar o arquivo com `mongosh --file` não mostra nenhum resultado | Cada consulta imprime os nomes encontrados |

### `resolucao/exercicios-operadores.js`

| Problema no original | Correção |
|---|---|
| Os comentários começam com `--` (comentário do SQL). Em JavaScript isso não é comentário; o arquivo não executa | Comentários com `//` |
| `use exercicio_operadores` só funciona digitado no shell, não em um arquivo | `use('exercicio_operadores');` |
| **Exercício 6** dividido em 6A e 6B: o enunciado pede **uma** consulta com idade entre 30 e 50, fora de Nova Serrana e ativo | Uma consulta com as três condições (as duas metades continuam no final, para comparar) |

O exercício 5 do original (`cidade $ne "Nova Serrana"` **e** `idade $lte 40`) já estava correto: "não moram em Nova Serrana nem têm mais de 40 anos" é exatamente isso.

### `resolucao/lista-exercicios-mongodb.js`

As 20 respostas do documento estavam corretas e foram mantidas, **sem mudança de lógica**; foram apenas reunidas em um script que executa do começo ao fim (seleção do banco, `printjson` e contagem de documentos afetados).

### `resolucao/crud_mongo/`

| Problema no original | Correção |
|---|---|
| `requirements.txt` listava só `pymongo`, mas `banco.py` importa `dotenv`: em um ambiente novo, `pip install -r requirements.txt` não instalava o `python-dotenv` e o programa não abria | `python-dotenv` acrescentado |
| Com a idade digitada como letras (por exemplo, `abc`), `int(input(...))` derrubava o programa com `ValueError` (reproduzido) | Função `ler_inteiro`, que repete a pergunta |
| **Atualizar:** quando o aluno existia, mas já estava no curso informado, nada era modificado (`modified_count` = 0) e o programa respondia **"Aluno não encontrado"**, que é falso (reproduzido) | Diferencia "não encontrado" (`matched_count` = 0) de "já estava neste curso" |
| O menu abria só de importar `main.py` (a chamada `menu()` ficava solta no fim do arquivo) | `if __name__ == "__main__":` |
| Sem `MONGO_URL`, `MongoClient(None)` conecta em silêncio no `localhost` e o erro só aparece na primeira operação | Mensagem clara logo ao iniciar |
| `.gitignore` não cobria `__pycache__/` nem `.venv/` | Acrescentados |

### Segurança: o arquivo `.env`

O CRUD guarda a conexão em um arquivo `.env`, que contém a **senha** do banco (no Atlas, a string de conexão traz usuário e senha). Por isso o `.gitignore` do CRUD lista o `.env`, **este repositório não contém o `.env`**, só o modelo `.env.example`, e o `.gitignore` da raiz do repositório também o bloqueia. Se uma senha de banco chegar a ser enviada ao GitHub, trocá-la no painel do provedor (no Atlas, em *Database Access*) é o que resolve: apagar o arquivo depois não basta, porque o histórico do Git guarda o conteúdo antigo. Também não vão ao repositório a pasta `__pycache__`, o `crud_mongo.zip` e os zips do projeto QRCode. As senhas dos scripts `mongosh/` são só textos de demonstração (`senha_demo_*`).

## Projeto QRCode (material de apoio)

O **QRCode** é um trabalho interdisciplinar em grupo, feito com outra turma de Engenharia de Software: um leitor de QR Code de notas fiscais (NFC-e) em React, Node/Express e **MongoDB**, com histórico de preços e correção de nomes de produtos duplicados. O código está no repositório do projeto, [itsmeraposo/QRcode](https://github.com/itsmeraposo/QRcode), e **não foi copiado para este repositório**: o trabalho é de um grupo e já tem o seu lugar no GitHub, então aqui ficam só o link e esta explicação. A apresentação técnica do projeto (17 slides) está em `material/qrcode-da-nota-fiscal-ao-insight.pdf`.

O projeto é um exemplo, em um sistema real, de vários pontos desta aula (conferido lendo o código; ele não foi executado aqui):

| Conceito da aula | Como aparece no QRCode |
|---|---|
| Coleções | quatro coleções: `purchases` (compras), `products`, `merge_rules` (regras de mesclagem de nomes) e `users` |
| Documento incorporado (*embedded*) | cada compra guarda a lista de `itens` e os dados do `emitente` **dentro** do próprio documento, o modelo incorporado dos slides |
| Referência entre coleções | os itens apontam para `products` por um campo `product_id`, parecido com uma chave estrangeira |
| Agregação (`aggregate`) | pipelines com `$match`, `$unwind` (desmonta o array de itens), `$group` com `$sum`, `$min`, `$first` e `$last`, `$sort` e `$limit`: contagem de quantas vezes cada produto foi comprado, menor preço unitário, último local de compra |
| Atualização (`updateOne`) | uso de `upsert` e do filtro `arrayFilters` para alterar **um item específico dentro do array** de uma compra |
| Conexão por variáveis de ambiente | a string de conexão (`MONGO_URI`) e o segredo do token (`JWT_SECRET`) vêm do ambiente; o repositório só traz o modelo `.env.example`, o mesmo cuidado do `crud_mongo` desta aula |

Os conceitos de `arrayFilters` e de `$unwind` sobre arrays não aparecem nos slides; vale ler o código do projeto como leitura de aprofundamento depois de fazer os gabaritos de `mongosh/`.

## Como executar

1. Tenha um MongoDB: instalado na máquina ([Community Server](https://www.mongodb.com/try/download/community)) ou na nuvem (conta gratuita no [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)), mais o [MongoDB Shell](https://www.mongodb.com/try/download/shell) (`mongosh`) com o caminho no `PATH`. O Compass (interface gráfica) também serve.
2. Rode os scripts:

```bash
mongosh --file resolucao/exercicios-comparacao.js
mongosh --file resolucao/exercicios-operadores.js
mongosh --file resolucao/lista-exercicios-mongodb.js
mongosh --file mongosh/01-ecommerce-incorporado.js
mongosh --file mongosh/02-gestao-financeira-referenciado.js
```

Sem argumentos, o `mongosh` conecta em `mongodb://localhost:27017`; para o Atlas, passe a string de conexão do seu cluster como primeiro argumento. Cada script **apaga o banco que ele mesmo usa** (`exercicios_comparacao`, `exercicio_operadores`, `lista_exercicios_mongodb`, `ecommerce` e `gestao_financeira`) antes de recriá-lo, então pode ser repetido; não rode em um servidor onde exista um banco com esses nomes que você queira preservar.
