-- Aula 03 - Atividade avaliativa 1: urna eletrônica
-- Cria o banco de dados da atividade.
--
-- COMO EXECUTAR (pgAdmin): conecte-se ao banco "postgres", abra a Query Tool,
-- selecione o comando e execute (F5). O PostgreSQL não permite
-- CREATE DATABASE dentro de um bloco com vários comandos enviados de uma vez.
-- COMO EXECUTAR (psql):    psql -U postgres -f 00-criar-banco.sql
--
-- O arquivo feito na aula (../resolucao-original/) não tinha este comando, mas os GRANT dele citam
-- o banco urna_eletronica (grant all privileges on database urna_eletronica ...), então ele precisa existir.

create database urna_eletronica;

-- Para refazer tudo do zero (conectado a outro banco, nunca ao que será apagado):
-- drop database urna_eletronica;
