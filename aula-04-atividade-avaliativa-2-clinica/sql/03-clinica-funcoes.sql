-- Aula 04 - Clínica - As 4 funções para o gestor
-- Banco: clinica_bd2   (execute depois do 02-clinica-dados.sql)
--
-- CORREÇÃO em relação ao arquivo do grupo (detalhes no README da aula): clientes_por_cidade() dava
--   ERROR: column reference "cidade" is ambiguous
-- e, mesmo sem esse erro, COUNT(*) devolve bigint e a coluna "quantidade" foi declarada INT.
-- As outras três funções já estavam corretas.

-- FUNÇÃO QUANTIDADE DE CLIENTES POR CIDADE:
CREATE OR REPLACE FUNCTION clientes_por_cidade()
RETURNS TABLE(cidade VARCHAR, quantidade INT) AS $$
BEGIN
    RETURN QUERY
    SELECT p.cidade, COUNT(*)::INT       -- p.cidade: sem o apelido, "cidade" é também a coluna de saída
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
