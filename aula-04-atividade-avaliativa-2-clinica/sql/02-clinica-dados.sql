-- Aula 04 - Clínica - Dados inseridos pelo grupo (cadastros e os 3 primeiros atendimentos)
-- Banco: clinica_bd2   (execute depois do 01-clinica-tabelas.sql)
--
-- O enunciado pede que os dados da planilha sejam inseridos MANUALMENTE, para entender a importância
-- dos relacionamentos. O arquivo entregue pelo grupo inseriu os cadastros e 3 dos 30 atendimentos
-- (e os 6 exames deles); os demais estão em 05-clinica-carga-completa.sql (acréscimo deste repositório).

-- INSERTS:

INSERT INTO Paciente (nome, telefone, cidade) VALUES
('Carlos Lima', '31999990008', 'Contagem'),
('João Martins', '31999990002', 'Nova Serrana'),
('Fernanda Alves', '31999990003', 'Divinópolis'),
('Ana Souza', '31999990005', 'Belo Horizonte'),
('Patricia Gomes', '31999990001', 'Belo Horizonte');

INSERT INTO Medico (nome) VALUES
('Dr. Renato'),
('Dr. Henrique'),
('Dr. Paula'),
('Dr. Camila');

INSERT INTO Tipo_exame (nome, valor) VALUES
('Glicose', 199.50),
('Hemograma', 164.60),
('Colesterol', 274.90),
('Raio-X', 257.60),
('Ultrassom', 302.80);

INSERT INTO Atendimento (data, paciente_id, medico_id) VALUES
('2025-02-18', 1, 1), -- Carlos Lima com Dr. Renato
('2025-02-06', 2, 2), -- João Martins com Dr. Henrique
('2025-05-16', 3, 2); -- Fernanda Alves com Dr. Henrique

-- Atendimento 1 (Carlos Lima, Dr. Renato)
INSERT INTO Exame (atendimento_id, tipo_exame_id, resultado, preco) VALUES
(1, 1, 'Alterado', 169),   -- Glicose
(1, 2, 'Normal', 107);     -- Hemograma

-- Atendimento 2 (João Martins, Dr. Henrique)
INSERT INTO Exame (atendimento_id, tipo_exame_id, resultado, preco) VALUES
(2, 4, 'Normal', 311),     -- Raio-X
(2, 5, 'Normal', 328);     -- Ultrassom

-- Atendimento 3 (Fernanda Alves, Dr. Henrique)
INSERT INTO Exame (atendimento_id, tipo_exame_id, resultado, preco) VALUES
(3, 4, 'Normal', 190),     -- Raio-X
(3, 3, 'Alterado', 241);   -- Colesterol
