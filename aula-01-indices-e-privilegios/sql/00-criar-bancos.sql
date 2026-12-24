-- Aula 01 - Índices e privilégios
-- Cria os bancos de dados usados nesta aula (um por parte da aula).
--
-- COMO EXECUTAR (pgAdmin): conecte-se ao banco "postgres", abra a Query Tool,
-- selecione UM comando por vez e execute (F5). O PostgreSQL não permite
-- CREATE DATABASE dentro de um bloco com vários comandos enviados de uma vez.
-- COMO EXECUTAR (psql):    psql -U postgres -f 00-criar-bancos.sql

-- Exemplos dos slides sobre índices (tabela produtos)
create database aula_indices;

-- Exercício dos slides: tabela clientes com 100.000 registros (fica em outro banco porque
-- o índice idx_nome_lower aparece nos dois e nomes de índice não se repetem no mesmo schema)
create database aula_clientes_100k;

-- Atividade avaliativa (índices, GRANT e REVOKE)
create database atividade_bd;

-- Demonstração dos slides de GRANT/REVOKE (usuario_teste)
create database aula_grant;

-- Exercício do cenário da empresa de software (admin_user, dev_user e read_user)
create database empresa_db;

-- Prática com Python e privilégios (CRUD de clientes feito pelo usuário dante)
create database bd2_aula2;

-- Para refazer tudo do zero (conectado a "postgres", nunca a um dos bancos que será apagado),
-- execute antes o 06-limpeza.sql, que apaga os bancos e os usuários de teste.
