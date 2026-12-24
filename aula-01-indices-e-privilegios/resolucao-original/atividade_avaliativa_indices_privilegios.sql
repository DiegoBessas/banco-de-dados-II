----------ÍNDICES----------

----------01----------
CREATE DATABASE atividade_bd;
----------------------

----------02----------
create table vendas (
	id serial primary key,
	cliente_id integer,
	data_venda date,
	valor numeric (14,2)
);

INSERT INTO vendas (cliente_id, data_venda, valor) VALUES
(1, '2026-01-10', 250.00),
(2, '2026-01-15', 120.50),
(3, '2026-02-01', 980.00);

create index idx_data on vendas (data_venda);
----------------------

----------03----------
create index idx_cliente_id_hash on vendas (cliente_id);
----------------------

----------04----------
create table clientes (
	id serial primary key,
	nome varchar (100),
	telefone varchar (15),
	cidade varchar (100)
);

INSERT INTO clientes (nome, telefone, cidade) VALUES
('Mariana', '34999999999', 'Nova Serrana'),
('Carlos', '34988888888', 'Belo Horizonte'),
('Ana', '34977777777', 'Divinópolis');
----------------------

----------05----------
create index idx_nome_lower on clientes (lower(nome));

-- Explicação: Esse índice melhora a performance porque
-- evita que o banco tenha que aplicar a função LOWER()
-- em todos os registros durante a busca.
-- Ele já armazena os valores normalizados,
-- permitindo acesso direto via índice.
----------------------

----------06----------
create table produtos (
	id serial primary key,
	descricao varchar (100),
	preco numeric (10,2)
);

INSERT INTO produtos (descricao, preco) VALUES
('Notebook', 3500.00),
('Mouse', 80.00),
('Teclado Mecânico', 250.00);
----------------------

----------07----------
create index idx_parcial on produtos (preco) where preco > 100;
----------------------


----------08----------
explain analyze select * from produtos where preco > 100;
----------------------

----------GRANT----------

----------09----------
create user analista with password 'senha123';
grant select on produtos to analista;
----------------------

----------10----------
create user editor with password 'senha456';
grant select, insert, update on produtos to editor;
----------------------

----------11----------
create user gestor with password 'senha789';
grant select on clientes to gestor;
----------------------

----------12----------
create user usuario_dev with password 'senha000';
grant select, insert, update on vendas to usuario_dev;
grant select, insert, update on produtos to usuario_dev;
----------------------

----------13----------
create user usuario_admin with password 'senha999';
grant all privileges on vendas to usuario_admin;
grant all privileges on produtos to usuario_admin;
grant all privileges on clientes to usuario_admin;
grant create on schema public to usuario_admin;
----------------------

----------REVOKE----------

----------14----------
revoke select on produtos from analista;
----------------------

----------15----------
revoke all privileges on produtos from editor;
----------------------

----------16----------
revoke select on categorias from analista;

-- Se tentar acessar:
-- select * from categorias;
-- Erro esperado:
-- ERROR: permission denied for table categorias
----------------------

----------17----------
revoke select, insert, update on vendas from usuario_dev;
revoke select, insert, update on produtos from usuario_dev;
----------------------

----------18----------
revoke delete on vendas from usuario_admin;
revoke delete on produtos from usuario_admin;
revoke delete on clientes from usuario_admin;
----------------------