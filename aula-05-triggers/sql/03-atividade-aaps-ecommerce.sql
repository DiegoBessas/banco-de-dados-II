-- Aula 05 - Atividade AAPS (e-commerce): cópia de ../resolucao/Atividade_AAPS.sql com o apagamento inicial e uma conferência no fim
-- Banco: ecommerce_triggers (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar).
-- Pode ser repetido: o início do script apaga e recria as tabelas.

drop table if exists log_pedidos, itens_pedido, pedidos, produtos, clientes cascade;

-- Aula 05 - Atividade AAPS: triggers de INSERT em um e-commerce (10 atividades)
-- Versão corrigida de resolucao-original/Atividade_AAPS.sql.
-- CORREÇÃO (a única de lógica): ORDEM DE DISPARO dos triggers BEFORE INSERT de itens_pedido.
--   O PostgreSQL executa triggers do mesmo momento e evento em ORDEM ALFABÉTICA do nome. No original,
--   "trg_calcular_subtotal" vinha antes de "trg_preencher_preco_unitario" ('c' < 'p'): o subtotal era calculado
--   com preco_unitario ainda NULL (resultado NULL), e só depois o preço era preenchido. Com isso, os itens
--   inseridos sem preço ficavam com subtotal NULL e o valor_total do pedido ficava errado.
--   Aqui os dois nomes ganharam um prefixo numérico que garante a ordem: 1) preencher o preço, 2) calcular o subtotal.
-- Use um banco novo e vazio.

-- Parte 1 — Estrutura do Banco de Dados

-- Clientes
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    email VARCHAR(100),
    data_cadastro TIMESTAMP
);

-- Produtos
CREATE TABLE produtos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    preco NUMERIC(10,2),
    estoque INTEGER,
    codigo VARCHAR(20)
);

-- Pedidos
CREATE TABLE pedidos (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER REFERENCES clientes(id),
    data_pedido TIMESTAMP,
    valor_total NUMERIC(10,2),
    status VARCHAR(30)
);

-- Itens do Pedido
CREATE TABLE itens_pedido (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER REFERENCES pedidos(id),
    produto_id INTEGER REFERENCES produtos(id),
    quantidade INTEGER,
    preco_unitario NUMERIC(10,2),
    subtotal NUMERIC(10,2)
);

-- Log de Pedidos
CREATE TABLE log_pedidos (
    id SERIAL PRIMARY KEY,
    pedido_id INTEGER,
    mensagem TEXT,
    data_evento TIMESTAMP DEFAULT NOW()
);

-- Parte 2 — Atividades Práticas (INSERT)

-- Atividade 1 — Preencher data automaticamente
CREATE OR REPLACE FUNCTION set_data_cadastro()
RETURNS TRIGGER AS $$
BEGIN
  NEW.data_cadastro := NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_data_cadastro
BEFORE INSERT ON clientes
FOR EACH ROW
EXECUTE FUNCTION set_data_cadastro();

INSERT INTO clientes (nome, email)
VALUES ('Maria Oliveira', 'maria@email.com');

SELECT * FROM clientes;

-- Atividade 2 — Nome do produto em maiúsculo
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

INSERT INTO produtos (nome, preco, estoque, codigo)
VALUES ('mouse sem fio', 120.00, 50, 'MS001');

SELECT * FROM produtos;

-- Atividade 3 — Status padrão do pedido
CREATE OR REPLACE FUNCTION set_status_pendente()
RETURNS TRIGGER AS $$
BEGIN
  NEW.status := 'PENDENTE';
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_status_pendente
BEFORE INSERT ON pedidos
FOR EACH ROW
EXECUTE FUNCTION set_status_pendente();

INSERT INTO pedidos (cliente_id, valor_total)
VALUES (1, 0);

SELECT * FROM pedidos;

--Atividade 4 — Calcular subtotal
CREATE OR REPLACE FUNCTION calcular_subtotal()
RETURNS TRIGGER AS $$
BEGIN
  NEW.subtotal := NEW.preco_unitario * NEW.quantidade;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Nome com prefixo "trg_2_": dispara DEPOIS de trg_1_preencher_preco_unitario (criado na atividade 5)
CREATE TRIGGER trg_2_calcular_subtotal
BEFORE INSERT ON itens_pedido
FOR EACH ROW
EXECUTE FUNCTION calcular_subtotal();

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unitario)
VALUES (1, 1, 3, 120.00);

SELECT * FROM itens_pedido;

-- Atividade 5 — Preencher preço automaticamente
CREATE OR REPLACE FUNCTION preencher_preco_unitario()
RETURNS TRIGGER AS $$
BEGIN
  SELECT preco INTO NEW.preco_unitario
  FROM produtos
  WHERE id = NEW.produto_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Nome com prefixo "trg_1_": dispara ANTES de trg_2_calcular_subtotal (ordem alfabética)
CREATE TRIGGER trg_1_preencher_preco_unitario
BEFORE INSERT ON itens_pedido
FOR EACH ROW
EXECUTE FUNCTION preencher_preco_unitario();

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade)
VALUES (1, 1, 2);

SELECT * FROM itens_pedido;

-- Atividade 6 — Atualizar estoque
CREATE OR REPLACE FUNCTION atualizar_estoque()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE produtos
  SET estoque = estoque - NEW.quantidade
  WHERE id = NEW.produto_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_estoque
AFTER INSERT ON itens_pedido
FOR EACH ROW
EXECUTE FUNCTION atualizar_estoque();

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade)
VALUES (1, 1, 5);

SELECT * FROM produtos;

-- Atividade 7 — Atualizar valor total do pedido
CREATE OR REPLACE FUNCTION atualizar_valor_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE pedidos
  SET valor_total = (
    SELECT SUM(subtotal)
    FROM itens_pedido
    WHERE pedido_id = NEW.pedido_id
  )
  WHERE id = NEW.pedido_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_valor_total
AFTER INSERT ON itens_pedido
FOR EACH ROW
EXECUTE FUNCTION atualizar_valor_total();

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade)
VALUES (1, 1, 1);

SELECT * FROM pedidos;

-- Atividade 8 — Definir data do pedido automaticamente
CREATE OR REPLACE FUNCTION set_data_pedido()
RETURNS TRIGGER AS $$
BEGIN
  NEW.data_pedido := NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_set_data_pedido
BEFORE INSERT ON pedidos
FOR EACH ROW
EXECUTE FUNCTION set_data_pedido();

INSERT INTO pedidos (cliente_id, valor_total)
VALUES (1, 0);

SELECT * FROM pedidos;

-- Atividade 9 — Criar log de novo pedido
CREATE OR REPLACE FUNCTION log_novo_pedido()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO log_pedidos(pedido_id, mensagem)
  VALUES (NEW.id, 'Novo pedido criado');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_novo_pedido
AFTER INSERT ON pedidos
FOR EACH ROW
EXECUTE FUNCTION log_novo_pedido();

INSERT INTO pedidos (cliente_id, valor_total)
VALUES (1, 0);

SELECT * FROM log_pedidos;

-- Atividade 10 — Log detalhado de item
CREATE OR REPLACE FUNCTION log_item_pedido()
RETURNS TRIGGER AS $$
DECLARE
  nome_produto VARCHAR(100);
BEGIN
  SELECT nome INTO nome_produto
  FROM produtos
  WHERE id = NEW.produto_id;

  INSERT INTO log_pedidos(pedido_id, mensagem)
  VALUES (NEW.pedido_id,
          'Item adicionado: ' || nome_produto ||
          ', Quantidade: ' || NEW.quantidade);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_item_pedido
AFTER INSERT ON itens_pedido
FOR EACH ROW
EXECUTE FUNCTION log_item_pedido();

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade)
VALUES (1, 1, 4);

SELECT * FROM log_pedidos;
-- ===============================================================
-- CONFERÊNCIA (não faz parte da atividade)
-- ===============================================================

-- Ordem em que os triggers de itens_pedido são disparados: BEFORE primeiro, e dentro de cada grupo, por nome
select tgname as trigger, case when tgtype & 2 = 2 then 'BEFORE' else 'AFTER' end as momento
from pg_trigger
where tgrelid = 'itens_pedido'::regclass and not tgisinternal
order by case when tgtype & 2 = 2 then 0 else 1 end, tgname;

-- O valor_total do pedido 1 tem de ser a soma dos subtotais (nenhum subtotal pode ficar NULL)
select p.id, p.valor_total, sum(i.subtotal) as soma_dos_subtotais, count(*) filter (where i.subtotal is null) as itens_sem_subtotal
from pedidos p join itens_pedido i on i.pedido_id = p.id
group by p.id, p.valor_total;
