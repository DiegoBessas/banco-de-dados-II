-- CRIAÇÃO DAS TABELAS:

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

-- FUNÇÃO QUANTIDADE DE CLIENTES POR CIDADE:

-- CORREÇÃO: no arquivo original, "SELECT cidade, COUNT(*) FROM Paciente GROUP BY cidade" dava
--   ERROR: column reference "cidade" is ambiguous   (cidade é, ao mesmo tempo, coluna da tabela e
--   coluna de saída do RETURNS TABLE), e COUNT(*) devolve bigint, enquanto "quantidade" é INT.
CREATE OR REPLACE FUNCTION clientes_por_cidade()
RETURNS TABLE(cidade VARCHAR, quantidade INT) AS $$
BEGIN
    RETURN QUERY
    SELECT p.cidade, COUNT(*)::INT
    FROM Paciente p
    GROUP BY p.cidade;
END;
$$ LANGUAGE plpgsql;

-- FUNÇÃO VALOR TOTAL AGRUPADO POR EXAME:

CREATE OR REPLACE FUNCTION valor_total_por_exame()
RETURNS TABLE(exame VARCHAR, total NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT t.nome, SUM(e.preco)
    FROM Exame e
    JOIN Tipo_exame t ON e.tipo_exame_id = t.tipo_exame_id
    GROUP BY t.nome;
END;
$$ LANGUAGE plpgsql;

-- FUNÇÃO VALOR TOTAL AGRUPADO POR CIDADE:

CREATE OR REPLACE FUNCTION valor_total_por_cidade()
RETURNS TABLE(cidade VARCHAR, total NUMERIC) AS $$
BEGIN
    RETURN QUERY
    SELECT p.cidade, SUM(e.preco)
    FROM Exame e
    JOIN Atendimento a ON e.atendimento_id = a.atendimento_id
    JOIN Paciente p ON a.paciente_id = p.paciente_id
    GROUP BY p.cidade;
END;
$$ LANGUAGE plpgsql;

-- FUNÇÃO RESULTADO DO EXAME POR ATENDIMENTO:

CREATE OR REPLACE FUNCTION resultado_por_atendimento(atendimento INT)
RETURNS TABLE(exame VARCHAR, resultado VARCHAR) AS $$
BEGIN
    RETURN QUERY
    SELECT t.nome, e.resultado
    FROM Exame e
    JOIN Tipo_exame t ON e.tipo_exame_id = t.tipo_exame_id
    WHERE e.atendimento_id = atendimento;
END;
$$ LANGUAGE plpgsql;