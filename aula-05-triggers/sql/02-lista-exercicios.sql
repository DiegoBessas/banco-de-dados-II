-- Aula 05 - Lista de exercícios de triggers (cópia de ../resolucao/Lista_Exercicios_Triggers.sql com o apagamento inicial e demonstrações extras no fim)
-- Banco: lista_triggers (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar).
-- Pode ser repetido: o início do script apaga e recria as tabelas.

drop table if exists itens_venda, log_status_pedidos, pedidos, historico_salarios, funcionarios, historico_precos,
  produtos_backup, produtos_excluidos, produtos, clientes_excluidos, clientes cascade;

-- Aula 05 - Lista de exercícios de triggers (15 exercícios: INSERT, UPDATE e DELETE)
-- Versão corrigida de resolucao-original/Lista_Exercicios_Triggers.sql. As funções e os triggers são os mesmos;
-- o que mudou foram os dados de teste e a troca dos triggers que foram substituídos (veja o README):
--   * cada exercício agora insere as linhas de que precisa (nos exercícios 9, 10 e 13 não havia dados);
--   * os testes de exclusão apagam por NOME, e não por id fixo (os ids 1, 3 e 4 não serviam: o 1 tem vendas
--     ligadas e o 3 e o 4 não existiam);
--   * os exercícios 12 e 14 "ajustam" o trigger do 11 e do 12: o antigo é apagado (DROP TRIGGER), senão os três
--     disparavam e cada exclusão gravava linhas duplicadas em produtos_excluidos.
-- Use um banco novo e vazio.

-- Parte 1 — Estrutura do Banco de Dados

-- 1. Tabela de clientes
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    data_cadastro DATE,
    data_atualizacao DATE
);

-- 2. Tabela de clientes excluídos
CREATE TABLE clientes_excluidos (
    id INTEGER,
    nome VARCHAR(100),
    email VARCHAR(100),
    data_exclusao DATE
);

-- 3. Tabela de produtos
CREATE TABLE produtos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    codigo VARCHAR(20),
    preco NUMERIC(10,2),
    estoque INTEGER,
    data_atualizacao DATE
);

-- 4. Tabela de produtos excluídos
CREATE TABLE produtos_excluidos (
    id INTEGER,
    nome VARCHAR(100),
    codigo VARCHAR(20),
    preco NUMERIC(10,2),
    estoque INTEGER,
    data_exclusao DATE,
    usuario VARCHAR(100)
);

-- 5. Tabela de backup de produtos
CREATE TABLE produtos_backup (
    id INTEGER,
    nome VARCHAR(100),
    codigo VARCHAR(20),
    preco NUMERIC(10,2),
    estoque INTEGER,
    data_atualizacao DATE
);

-- 6. Tabela de histórico de preços
CREATE TABLE historico_precos (
    id SERIAL PRIMARY KEY,
    produto_id INTEGER,
    preco_antigo NUMERIC(10,2),
    preco_novo NUMERIC(10,2),
    data_alteracao TIMESTAMP DEFAULT NOW()
);

-- 7. Tabela de funcionários
CREATE TABLE funcionarios (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    salario NUMERIC(10,2)
);

-- 8. Tabela de histórico de salários
CREATE TABLE historico_salarios (
    id SERIAL PRIMARY KEY,
    funcionario_id INTEGER,
    salario_antigo NUMERIC(10,2),
    salario_novo NUMERIC(10,2),
    data_alteracao TIMESTAMP DEFAULT NOW()
);

-- 9. Tabela de pedidos
CREATE TABLE pedidos (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER REFERENCES clientes(id),
    status VARCHAR(30),
    data_pedido DATE DEFAULT CURRENT_DATE
);

-- 10. Tabela de log de status dos pedidos
CREATE TABLE log_status_pedidos (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER,
    status_antigo VARCHAR(30),
    status_novo VARCHAR(30),
    data_alteracao TIMESTAMP DEFAULT NOW()
);

-- 11. Tabela de itens de venda
CREATE TABLE itens_venda (
    id SERIAL PRIMARY KEY,
    produto_id INTEGER REFERENCES produtos(id),
    preco_unitario NUMERIC(10,2),
    quantidade INTEGER,
    valor_total NUMERIC(10,2)
);

-- Parte 2 — Exercícios de INSERT

-- Exercício 1 — Preencher data de cadastro automaticamente
CREATE OR REPLACE FUNCTION set_data_cadastro()
RETURNS TRIGGER AS $$
BEGIN
  NEW.data_cadastro := CURRENT_DATE;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_data_cadastro
BEFORE INSERT ON clientes
FOR EACH ROW
EXECUTE FUNCTION set_data_cadastro();

INSERT INTO clientes (nome, email)
VALUES ('Carlos Silva', 'carlos@email.com');

SELECT * FROM clientes;

-- Exercício 2 — Nome do produto em maiúsculo
CREATE OR REPLACE FUNCTION uppercase_nome_produto()
RETURNS TRIGGER AS $$
BEGIN
  NEW.nome := UPPER(NEW.nome);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_uppercase_nome_produto
BEFORE INSERT ON produtos
FOR EACH ROW
EXECUTE FUNCTION uppercase_nome_produto();

INSERT INTO produtos (nome, preco, estoque)
VALUES ('Mouse Gamer', 150.00, 10);

SELECT * FROM produtos;

-- Exercício 3 — Gerar código automático do produto
CREATE OR REPLACE FUNCTION gerar_codigo_produto()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE produtos
  SET codigo = 'PROD-' || NEW.id
  WHERE id = NEW.id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_gerar_codigo_produto
AFTER INSERT ON produtos
FOR EACH ROW
EXECUTE FUNCTION gerar_codigo_produto();

INSERT INTO produtos (nome, preco, estoque)
VALUES ('Teclado Mecânico', 300.00, 5);

-- O produto 1 foi inserido antes de este trigger existir, por isso ficou sem código. Preenche os que faltam:
UPDATE produtos SET codigo = 'PROD-' || id WHERE codigo IS NULL;

SELECT * FROM produtos;

-- Exercício 4 — Calcular valor total do item de venda
CREATE OR REPLACE FUNCTION calcular_valor_total()
RETURNS TRIGGER AS $$
BEGIN
  NEW.valor_total := NEW.preco_unitario * NEW.quantidade;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calcular_valor_total
BEFORE INSERT ON itens_venda
FOR EACH ROW
EXECUTE FUNCTION calcular_valor_total();

INSERT INTO itens_venda (produto_id, preco_unitario, quantidade)
VALUES (1, 50.00, 3);

SELECT * FROM itens_venda;

-- Exercício 5 — Atualizar estoque após inserir item de venda
CREATE OR REPLACE FUNCTION atualizar_estoque_produto()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE produtos
  SET estoque = estoque - NEW.quantidade
  WHERE id = NEW.produto_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_estoque_produto
AFTER INSERT ON itens_venda
FOR EACH ROW
EXECUTE FUNCTION atualizar_estoque_produto();

SELECT id, nome, estoque FROM produtos WHERE id = 1;

INSERT INTO itens_venda (produto_id, preco_unitario, quantidade)
VALUES (1, 100.00, 2);

SELECT id, nome, estoque FROM produtos WHERE id = 1;

-- Parte 3 — Exercícios de UPDATE

-- Exercício 6 — Atualizar data de modificação

CREATE OR REPLACE FUNCTION atualizar_data_modificacao()
RETURNS TRIGGER AS $$
BEGIN
  NEW.data_atualizacao := CURRENT_DATE;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_data_modificacao
BEFORE UPDATE ON produtos
FOR EACH ROW
EXECUTE FUNCTION atualizar_data_modificacao();

UPDATE produtos
SET preco = 200.00
WHERE id = 1;

SELECT id, nome, preco, data_atualizacao
FROM produtos
WHERE id = 1;

-- Exercício 7 — Nome do produto em maiúsculo ao editar
CREATE OR REPLACE FUNCTION uppercase_nome_produto_update()
RETURNS TRIGGER AS $$
BEGIN
  NEW.nome := UPPER(NEW.nome);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_uppercase_nome_produto_update
BEFORE UPDATE ON produtos
FOR EACH ROW
EXECUTE FUNCTION uppercase_nome_produto_update();

UPDATE produtos
SET nome = 'teclado mecanico'
WHERE id = 1;

SELECT id, nome
FROM produtos
WHERE id = 1;

-- Exercício 8 — Auditoria de alteração de preço
CREATE OR REPLACE FUNCTION auditoria_preco() 
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.preco IS DISTINCT FROM OLD.preco THEN
    INSERT INTO historico_precos (produto_id, preco_antigo, preco_novo)
    VALUES (OLD.id, OLD.preco, NEW.preco);
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_preco
AFTER UPDATE ON produtos
FOR EACH ROW
EXECUTE FUNCTION auditoria_preco();

UPDATE produtos
SET preco = 350.00
WHERE id = 1;

SELECT * FROM historico_precos
WHERE produto_id = 1;

--Exercício 9 — Registrar mudança de status de pedidos
CREATE OR REPLACE FUNCTION log_status_pedido()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    INSERT INTO log_status_pedidos (pedido_id, status_antigo, status_novo)
    VALUES (OLD.id, OLD.status, NEW.status);
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_status_pedido
AFTER UPDATE ON pedidos
FOR EACH ROW
EXECUTE FUNCTION log_status_pedido();

-- Dados do teste (a tabela pedidos estava vazia, e o UPDATE não alterava nada)
INSERT INTO clientes (nome, email) VALUES ('Ana Souza', 'ana@email.com');
INSERT INTO pedidos (cliente_id, status)
VALUES ((SELECT id FROM clientes WHERE nome = 'Ana Souza'), 'PENDENTE');

UPDATE pedidos
SET status = 'PAGO'
WHERE id = 1;

-- Outro campo muda, o status permanece: nada deve ser gravado
UPDATE pedidos
SET data_pedido = CURRENT_DATE - 1
WHERE id = 1;

SELECT * FROM log_status_pedidos
WHERE pedido_id = 1;      -- 1 linha: PENDENTE -> PAGO

-- Exercício 10 — Registrar alteração de salário
CREATE OR REPLACE FUNCTION auditoria_salario()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.salario IS DISTINCT FROM OLD.salario THEN
    INSERT INTO historico_salarios (funcionario_id, salario_antigo, salario_novo)
    VALUES (OLD.id, OLD.salario, NEW.salario);
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_salario
AFTER UPDATE ON funcionarios
FOR EACH ROW
EXECUTE FUNCTION auditoria_salario();

-- Dados do teste (a tabela funcionarios estava vazia)
INSERT INTO funcionarios (nome, salario) VALUES ('João Pereira', 4000.00);

UPDATE funcionarios
SET salario = 5000.00
WHERE id = 1;

SELECT * FROM historico_salarios
WHERE funcionario_id = 1;

-- Parte 4 — Exercícios de DELETE

--Exercício 11 — Log de exclusão de produto
CREATE OR REPLACE FUNCTION log_exclusao_produto()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO produtos_excluidos (id, nome, data_exclusao)
  VALUES (OLD.id, OLD.nome, CURRENT_DATE);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_exclusao_produto
AFTER DELETE ON produtos
FOR EACH ROW
EXECUTE FUNCTION log_exclusao_produto();

-- Dados do teste: o produto 1 tem itens de venda (FK) e não pode ser excluído; usa-se um produto novo
INSERT INTO produtos (nome, preco, estoque) VALUES ('Cabo HDMI', 30.00, 100);

DELETE FROM produtos WHERE nome = 'CABO HDMI';

SELECT * FROM produtos_excluidos WHERE nome = 'CABO HDMI';

-- Exercício 12 — Registrar o usuário que excluiu o produto
CREATE OR REPLACE FUNCTION log_exclusao_produto_usuario()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO produtos_excluidos (id, nome, data_exclusao, usuario)
  VALUES (OLD.id, OLD.nome, CURRENT_DATE, CURRENT_USER);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- O exercício pede "ajuste ou crie": este trigger substitui o do exercício 11. Sem apagar o antigo,
-- cada DELETE gravava duas linhas.
DROP TRIGGER IF EXISTS trg_log_exclusao_produto ON produtos;

CREATE TRIGGER trg_log_exclusao_produto_usuario
AFTER DELETE ON produtos
FOR EACH ROW
EXECUTE FUNCTION log_exclusao_produto_usuario();

INSERT INTO produtos (nome, preco, estoque) VALUES ('Fone de Ouvido', 80.00, 20);

DELETE FROM produtos WHERE nome = 'FONE DE OUVIDO';

SELECT * FROM produtos_excluidos WHERE nome = 'FONE DE OUVIDO';   -- 1 linha, com o usuário

-- Exercício 13 — Registrar exclusão de cliente
CREATE OR REPLACE FUNCTION log_exclusao_cliente()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO clientes_excluidos (id, nome, email, data_exclusao)
  VALUES (OLD.id, OLD.nome, OLD.email, CURRENT_DATE);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_exclusao_cliente
AFTER DELETE ON clientes
FOR EACH ROW
EXECUTE FUNCTION log_exclusao_cliente();

DELETE FROM clientes WHERE nome = 'Carlos Silva';   -- (a Ana Souza tem pedido e não pode ser excluída)

SELECT * FROM clientes_excluidos WHERE nome = 'Carlos Silva';

-- Exercício 14 — Auditoria completa do produto excluído
CREATE OR REPLACE FUNCTION auditoria_exclusao_produto()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO produtos_excluidos (id, nome, codigo, preco, estoque, data_exclusao, usuario)
  VALUES (OLD.id, OLD.nome, OLD.codigo, OLD.preco, OLD.estoque, CURRENT_DATE, CURRENT_USER);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- Este trigger completa o do exercício 12 (que gravava só id, nome, data e usuário): apaga o anterior.
DROP TRIGGER IF EXISTS trg_log_exclusao_produto_usuario ON produtos;

CREATE TRIGGER trg_auditoria_exclusao_produto
AFTER DELETE ON produtos
FOR EACH ROW
EXECUTE FUNCTION auditoria_exclusao_produto();

INSERT INTO produtos (nome, preco, estoque) VALUES ('Webcam', 250.00, 8);

DELETE FROM produtos WHERE nome = 'WEBCAM';

SELECT * FROM produtos_excluidos WHERE nome = 'WEBCAM';   -- 1 linha, com código, preço, estoque e usuário

-- Exercício 15 — Backup antes da exclusão
CREATE OR REPLACE FUNCTION backup_produto()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO produtos_backup (id, nome, codigo, preco, estoque, data_atualizacao)
  VALUES (OLD.id, OLD.nome, OLD.codigo, OLD.preco, OLD.estoque, OLD.data_atualizacao);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_backup_produto
BEFORE DELETE ON produtos
FOR EACH ROW
EXECUTE FUNCTION backup_produto();

INSERT INTO produtos (nome, preco, estoque) VALUES ('Hub USB', 90.00, 12);

SELECT * FROM produtos WHERE nome = 'HUB USB';

DELETE FROM produtos WHERE nome = 'HUB USB';

SELECT * FROM produtos_backup WHERE nome = 'HUB USB';      -- o backup (BEFORE DELETE)
SELECT * FROM produtos_excluidos WHERE nome = 'HUB USB';   -- e a auditoria do exercício 14 (AFTER DELETE)
-- ===============================================================
-- DEMONSTRAÇÕES EXTRAS (não fazem parte da lista)
-- ===============================================================

-- 1) Por que o produto 1 não podia ser excluído: ele tem itens de venda ligados (chave estrangeira).
--    O DELETE falha e, como o AFTER DELETE só roda se a exclusão acontecer, nenhum log é gravado.
do $$
begin
    delete from produtos where id = 1;
exception when foreign_key_violation then
    raise notice 'Não foi possível excluir o produto 1: %', sqlerrm;
end $$;

select count(*) as produto_1_ainda_existe from produtos where id = 1;   -- 1

-- 2) Os triggers que ficaram ativos na tabela produtos, na ordem em que são disparados (alfabética, por nome)
select tgname as trigger, case when tgtype & 2 = 2 then 'BEFORE' else 'AFTER' end as momento,
       case when tgtype & 4 = 4 then 'INSERT ' else '' end ||
       case when tgtype & 8 = 8 then 'DELETE ' else '' end ||
       case when tgtype & 16 = 16 then 'UPDATE' else '' end as eventos
from pg_trigger
where tgrelid = 'produtos'::regclass and not tgisinternal
order by tgname;
