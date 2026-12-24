-- Aula 04 - Atividade avaliativa 2 (clínica) e prova da 1ª etapa (cursos e matrículas)
-- Cria os bancos de dados usados nesta aula.
--
-- COMO EXECUTAR (pgAdmin): conecte-se ao banco "postgres", abra a Query Tool,
-- selecione UM comando por vez e execute (F5). O PostgreSQL não permite
-- CREATE DATABASE dentro de um bloco com vários comandos enviados de uma vez.
-- COMO EXECUTAR (psql):    psql -U postgres -f 00-criar-bancos.sql

-- Atividade em grupo: banco normalizado da clínica
create database clinica_bd2;

-- Prova da 1ª etapa: cursos, instrutores e matrículas
create database prova_cursos;

-- Para refazer tudo do zero (conectado a outro banco, nunca ao que será apagado):
-- drop database clinica_bd2;
-- drop database prova_cursos;
