-- Aula 04 - Clínica - Modelo normalizado (3FN): criação das tabelas (DDL)
-- Banco: clinica_bd2   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
-- Os scripts 01 a 06 devem ser executados em ordem. Este script apaga e recria as tabelas, então
-- pode ser repetido (os dados anteriores são perdidos).
--
-- Da planilha única (30 linhas, com Exame1/Resultado1/Preco1 e Exame2/Resultado2/Preco2 na mesma linha)
-- saem 5 tabelas: paciente, medico, tipo_exame (o catálogo de exames), atendimento (a consulta) e
-- exame (cada exame realizado em um atendimento, com resultado e preço cobrado).

drop table if exists exame, atendimento, tipo_exame, medico, paciente cascade;

CREATE TABLE Paciente (
    paciente_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(25),
    cidade VARCHAR(100)
);

CREATE TABLE Medico (
    medico_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE Tipo_exame (
    tipo_exame_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    valor NUMERIC(10,2)
);

CREATE TABLE Atendimento (
    atendimento_id SERIAL PRIMARY KEY,
    data DATE NOT NULL,
    paciente_id INT REFERENCES Paciente(paciente_id),
    medico_id INT REFERENCES Medico(medico_id)
);

CREATE TABLE Exame (
    exame_id SERIAL PRIMARY KEY,
    atendimento_id INT REFERENCES Atendimento(atendimento_id),
    tipo_exame_id INT REFERENCES Tipo_exame(tipo_exame_id),
    resultado VARCHAR(50),
    preco NUMERIC(10,2)
);
