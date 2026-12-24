create table produtos (
	id serial primary key,
	nome varchar (100),
	preco numeric (14,2),
	estoque integer,
	preco_total numeric (14,2)
)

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

create table historico (
	id serial primary key,
	preco_antigo numeric (14,2),
	preco_novo numeric (14,2),
	produto_id integer
)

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

CREATE TRIGGER tg_insert
BEFORE INSERT or update ON produtos
FOR EACH ROW
EXECUTE FUNCTION fn_insert();

update produtos set preco = 80
where id = 1;

create table auditoria_produtos (
	id serial primary key,
	produto_id integer,
	data_exclusao date,
	usuario varchar
)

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

INSERT INTO produtos (nome, preco, estoque) VALUES
('Mouse', 50.00, 2),
('Teclado', 60.00, 3),
('Monitor', 70.00, 4),
('Gabinete', 80.00, 5),
('Placa de vídeo', 90.00, 6);

