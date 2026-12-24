-- Aula 05 - Triggers: os exemplos dos slides e da aula, passo a passo, com a consulta que mostra o efeito de cada um.
-- Banco: aula_triggers (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar).
-- Pode ser repetido: apaga e recria as tabelas. (As funções usam CREATE OR REPLACE.)
--
-- Se no pgAdmin você executar tudo de uma vez, só aparece o resultado do último SELECT; para ver cada um,
-- selecione o trecho e execute separadamente (ou use o psql).

drop table if exists historico, auditoria_produtos, produtos cascade;

-- ---------------------------------------------------------------
-- 1) INSERT: só existe NEW. BEFORE INSERT calcula o preco_total antes de gravar.
-- ---------------------------------------------------------------
create table produtos (
	id serial primary key,
	nome varchar (100),
	preco numeric (14,2),
	estoque integer,
	preco_total numeric (14,2)
);

CREATE OR REPLACE FUNCTION fn_insert()
RETURNS TRIGGER AS $$
BEGIN
	NEW.preco_total := NEW.preco * NEW.estoque;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_insert
BEFORE INSERT ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_insert();

INSERT INTO produtos (nome, preco, estoque)
VALUES ('Mouse', 50.00, 2);

select * from produtos;    -- preco_total = 100.00, que não foi informado no INSERT

-- ---------------------------------------------------------------
-- 2) UPDATE: existem OLD e NEW. AFTER UPDATE grava o histórico de preços.
-- ---------------------------------------------------------------
create table historico (
	id serial primary key,
	preco_antigo numeric (14,2),
	preco_novo numeric (14,2),
	produto_id integer
);

CREATE OR REPLACE FUNCTION fn_update()
RETURNS TRIGGER AS $$
BEGIN
	IF OLD.preco <> NEW.preco THEN
	INSERT INTO historico (preco_antigo, preco_novo, produto_id) VALUES
	(OLD.preco, NEW.preco, OLD.id);
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_update
AFTER UPDATE ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_update();

update produtos set preco = 70
where id = 1;

select * from historico;   -- 1 linha: 50.00 -> 70.00
select * from produtos;    -- ATENÇÃO: preco_total continua 100.00 (50 x 2): o trigger de INSERT não roda no UPDATE

-- ---------------------------------------------------------------
-- 3) O mesmo trigger de cálculo, agora também no UPDATE
-- ---------------------------------------------------------------
-- tg_insert já existe; seguindo o roteiro da aula, apaga-se o antigo antes de criar o novo
-- (a partir do PostgreSQL 14 também existe CREATE OR REPLACE TRIGGER).
DROP TRIGGER tg_insert ON produtos;

CREATE TRIGGER tg_insert
BEFORE INSERT or update ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_insert();

update produtos set preco = 80
where id = 1;

select * from produtos;    -- preco_total = 160.00 (80 x 2): o BEFORE UPDATE recalculou antes de gravar
select * from historico;   -- 2 linhas: 50 -> 70 e 70 -> 80 (o AFTER UPDATE roda depois do BEFORE)

-- ---------------------------------------------------------------
-- 4) DELETE: só existe OLD. AFTER DELETE grava quem apagou e quando.
-- ---------------------------------------------------------------
create table auditoria_produtos (
	id serial primary key,
	produto_id integer,
	data_exclusao date,
	usuario varchar
);

CREATE OR REPLACE FUNCTION fn_delete()
RETURNS TRIGGER AS $$
BEGIN
	INSERT INTO auditoria_produtos (produto_id, data_exclusao, usuario)
	VALUES(OLD.id, CURRENT_DATE, CURRENT_USER);
	RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_delete
AFTER DELETE ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_delete();

delete from produtos where nome = 'Mouse';

select * from auditoria_produtos;   -- 1 linha: produto 1, hoje, o usuário atual

-- ---------------------------------------------------------------
-- 5) Vários registros de uma vez
-- ---------------------------------------------------------------
INSERT INTO produtos (nome, preco, estoque) VALUES
('Mouse', 50.00, 2),
('Teclado', 60.00, 3),
('Monitor', 70.00, 4),
('Gabinete', 80.00, 5),
('Placa de vídeo', 90.00, 6);

select * from produtos order by id;   -- preco_total preenchido nas 5 linhas (o trigger dispara 1 vez por linha)

-- ---------------------------------------------------------------
-- 6) FOR EACH ROW x FOR EACH STATEMENT (exemplo do slide)
-- ---------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_log_comando()
RETURNS TRIGGER AS $$
BEGIN
  RAISE NOTICE 'Um comando UPDATE foi executado na tabela produtos';
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_log_comando
AFTER UPDATE ON produtos
FOR EACH STATEMENT
EXECUTE FUNCTION fn_log_comando();

-- Atualiza 5 linhas: a mensagem aparece UMA vez (FOR EACH STATEMENT), mas o tg_update (FOR EACH ROW)
-- grava 5 linhas no histórico, uma por produto.
UPDATE produtos SET preco = preco + 10;

select count(*) as linhas_no_historico from historico;   -- 2 + 5 = 7
select * from produtos order by id;                      -- preco_total recalculado em todas as linhas
