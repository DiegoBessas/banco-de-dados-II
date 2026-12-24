-- Aula 05 - Triggers: cria os bancos usados nesta aula (um por script, para os nomes de tabelas não se misturarem,
-- já que "produtos", "clientes" e "pedidos" aparecem com colunas diferentes em cada atividade).
--
-- COMO EXECUTAR (pgAdmin): conecte-se ao banco "postgres", abra a Query Tool, selecione UM comando por vez e
-- execute (F5): o PostgreSQL não permite CREATE DATABASE junto com outros comandos.
-- COMO EXECUTAR (psql):    psql -U postgres -f 00-criar-bancos.sql

create database aula_triggers;        -- 01: exemplos dos slides (produtos, historico, auditoria_produtos)
create database lista_triggers;       -- 02: lista de 15 exercícios (INSERT, UPDATE e DELETE)
create database ecommerce_triggers;   -- 03: atividade AAPS (e-commerce)
create database prova_triggers;       -- 04: prova da 2ª etapa (questões 8 e 9)

-- Para refazer do zero (conectado a outro banco):
-- drop database aula_triggers;  drop database lista_triggers;  drop database ecommerce_triggers;  drop database prova_triggers;
