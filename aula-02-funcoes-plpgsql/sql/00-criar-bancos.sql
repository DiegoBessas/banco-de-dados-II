-- Aula 02 - Funções em PL/pgSQL
-- Cria os bancos de dados usados nesta aula.
--
-- COMO EXECUTAR (pgAdmin): conecte-se ao banco "postgres", abra a Query Tool,
-- selecione UM comando por vez e execute (F5). O PostgreSQL não permite
-- CREATE DATABASE dentro de um bloco com vários comandos enviados de uma vez.
-- COMO EXECUTAR (psql):    psql -U postgres -f 00-criar-bancos.sql

-- Exemplos dos slides (somar, saudacao, produtos_por_categoria, classificar_nota, contar_pares...)
create database aula_funcoes;

-- Os 8 exercícios dos slides (tabela produtos: dobrar_valor ... calcular_preco_total)
create database exercicios_funcoes;

-- Atividade avaliativa (6 funções) e lista de exercícios de IF (6 funções): não usam tabelas
create database atividade_funcoes;

-- Para refazer tudo do zero (conectado a outro banco, nunca ao que será apagado):
-- drop database aula_funcoes;
-- drop database exercicios_funcoes;
-- drop database atividade_funcoes;
