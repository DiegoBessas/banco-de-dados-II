# Banco de Dados II

Atividades, exercícios e scripts da disciplina de **Banco de Dados II** do curso de **Engenharia de Software** da **FANS — Faculdade de Nova Serrana** (Nova Serrana, MG). O material de cada aula fica em uma pasta própria, com os arquivos originais (slides e enunciados), os scripts testados e um README que explica o contexto, os conceitos e como executar. É a continuação do repositório de Banco de Dados I, com o mesmo padrão de organização.

## Sobre a disciplina

Disciplina cursada no **3º período**, com o professor **Saulo Morais**. Aprofunda o **PostgreSQL** (índices, controle de acesso, funções em PL/pgSQL e triggers), passa por duas **atividades avaliativas** que juntam o conteúdo (uma urna eletrônica e a normalização de uma planilha de clínica) e termina com os bancos **NoSQL**, usando o **MongoDB**. As ferramentas são o **pgAdmin** e o `psql` para o PostgreSQL, e o `mongosh` ou o Compass para o MongoDB.

## Aulas

| Aula | Tema | Conteúdo |
|---|---|---|
| [01](aula-01-indices-e-privilegios/) | Índices e privilégios | Índices B-Tree, Hash, composto, parcial e funcional, `EXPLAIN ANALYZE` (incluindo teste com 100 mil linhas), usuários, `GRANT` e `REVOKE`; atividade avaliativa de 18 itens, exercícios de privilégios e programas em Python |
| [02](aula-02-funcoes-plpgsql/) | Funções em PL/pgSQL | Funções com parâmetros, variáveis, `IF`/`CASE`, `FOR`, que devolvem valor, tabela ou nada; 8 exercícios, atividade avaliativa de 6 funções e lista de 6 exercícios de `IF` |
| [03](aula-03-atividade-avaliativa-1-urna-eletronica/) | Atividade avaliativa 1: urna eletrônica | Banco de uma urna eletrônica: voto só por função (`SECURITY DEFINER`), controle de voto duplo com `FOR UPDATE`, apuração, índices, três perfis de usuário e sistema em Python |
| [04](aula-04-atividade-avaliativa-2-clinica/) | Atividade avaliativa 2: normalização de uma planilha (clínica) | Da planilha de 30 atendimentos ao modelo em 3FN, diagrama ER, DDL, usuário do gestor e 4 funções; mais a prova da 1ª etapa (cursos e matrículas) |
| [05](aula-05-triggers/) | Triggers (gatilhos) | `NEW` e `OLD`, `BEFORE` e `AFTER`, `FOR EACH ROW` e `FOR EACH STATEMENT`, ordem de disparo; exemplos dos slides, lista de 15 exercícios, atividade AAPS (e-commerce) e questões 8 e 9 da prova da 2ª etapa |
| [06](aula-06-nosql-mongodb/) | NoSQL e MongoDB | Tipos de NoSQL, JSON, `mongosh`, operadores de comparação e lógicos, `insert`/`find`/`update`/`delete`, relacionamentos incorporado e referenciado, agregação; lista de 20 exercícios, CRUD em Python com `pymongo` e gabaritos de referência de dois projetos |

As aulas 01 a 06 cobrem todo o material da disciplina enviado até aqui.

## Estrutura

```
banco-de-dados-II/
├── README.md
├── .gitignore
├── aula-01-indices-e-privilegios/
│   ├── README.md              # contexto, conceitos, atividades e como executar
│   ├── material/              # slides e enunciados originais (PDF) e errata dos slides
│   ├── resolucao/             # resolução dos exercícios, corrigida
│   ├── resolucao-original/    # arquivos como foram feitos na aula, antes das correções
│   ├── python/                # programas em Python que usam o banco
│   └── sql/                   # scripts SQL executáveis
├── aula-02-funcoes-plpgsql/
│   ├── README.md
│   ├── material/              # slides, enunciados e errata dos slides
│   ├── resolucao/
│   ├── resolucao-original/
│   └── sql/
├── aula-03-atividade-avaliativa-1-urna-eletronica/
│   ├── README.md
│   ├── material/              # enunciado
│   ├── resolucao/
│   ├── resolucao-original/
│   ├── python/                # sistema em Python
│   └── sql/
├── aula-04-atividade-avaliativa-2-clinica/
│   ├── README.md
│   ├── material/              # enunciado e planilha não normalizada
│   ├── diagrama/              # diagrama ER (PNG e Mermaid)
│   ├── resolucao/
│   ├── resolucao-original/
│   └── sql/
├── aula-05-triggers/
│   ├── README.md
│   ├── material/              # slides, enunciados e errata dos slides
│   ├── resolucao/
│   ├── resolucao-original/
│   └── sql/
└── aula-06-nosql-mongodb/
    ├── README.md
    ├── material/              # slides, enunciado, apresentação do projeto QRCode e errata
    ├── resolucao/             # scripts do mongosh e CRUD em Python, corrigidos
    ├── resolucao-original/
    └── mongosh/               # gabaritos de referência dos dois projetos dos slides
```

## Como usar

1. Instale o [PostgreSQL](https://www.postgresql.org/download/) (os scripts foram testados na versão 16) e, se quiser uma interface gráfica, o [pgAdmin](https://www.pgadmin.org/). Para a aula 06, instale também o MongoDB e o `mongosh` (ou use o MongoDB Atlas), e o Python 3 para os programas em Python.
2. Entre na pasta da aula e leia o `README.md` dela: ele traz a ordem de execução dos scripts, tanto pelo pgAdmin quanto pelo `psql`.
3. Os scripts de cada aula criam bancos de teste próprios (por exemplo, `aula_indices`, `aula_funcoes`, `urna_eletronica`, `clinica_bd2`, `aula_triggers` e, no MongoDB, `ecommerce`), sem tocar em outros bancos do servidor. Cada script que recria um banco ou tabela avisa no cabeçalho.
4. Os **usuários** (roles) do PostgreSQL pertencem ao servidor inteiro, e não a um banco. Os scripts criam usuários de demonstração (como `mesario`, `analista` e `gestor_clinica`) com senhas do tipo `senha_demo_...`, **apenas para laboratório local**.

## Convenções do repositório

- Uma pasta por aula, nomeada `aula-NN-tema`.
- Scripts SQL numerados (`00-`, `01-`, ...) na ordem em que devem ser executados.
- Material original em `material/`, sem alterações; respostas dos exercícios em `resolucao/` (já corrigidas). Os arquivos originais, como foram feitos na aula, ficam preservados em `resolucao-original/`, para comparação.
- O que foi **acrescentado** a este repositório, e não veio do material da aula (gabaritos, scripts de carga, errata), vem identificado no README e no cabeçalho do arquivo.
- Nenhuma senha, string de conexão ou arquivo `.env` real é guardado no repositório; só modelos como `.env.example`. Os usuários de demonstração usam senhas fictícias.
- Os scripts SQL foram executados no PostgreSQL 16 para conferir os resultados mostrados nos READMEs. Os scripts de MongoDB da aula 06 foram executados em um **simulador** (não em um MongoDB real); isso está dito no README da aula.
