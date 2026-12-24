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
-- CORREÇÃO: faltava USING HASH; sem ele o índice criado era um B-Tree comum.
create index idx_cliente_id_hash on vendas using hash (cliente_id);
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

-- CORREÇÃO: o item 7 pede 1.000 registros, com preços menores e maiores que 100,00
-- (o arquivo original inserira apenas 3). 950 produtos de 1,00 a 99,99 e 50 de 100,01 a 5.000,00.
insert into produtos (descricao, preco)
select 'Produto ' || g,
       case when g <= 950 then round((1 + random() * 98.99)::numeric, 2)
            else round((100.01 + random() * 4899.99)::numeric, 2) end
from generate_series(1, 1000) g;
analyze produtos;
----------------------


----------08----------
-- CORREÇÃO: com apenas 3 linhas o planejador sempre escolhe Seq Scan; com as 1.000 linhas do item 7
-- o índice parcial passa a ser usado (Bitmap Index Scan em idx_parcial). Para ver o "antes":
set enable_indexscan = off;
set enable_bitmapscan = off;
explain analyze select * from produtos where preco > 100;   -- Seq Scan
reset enable_indexscan;
reset enable_bitmapscan;
explain analyze select * from produtos where preco > 100;   -- usa o índice parcial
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
-- CORREÇÃO: o enunciado pede dev_user (o arquivo original criou usuario_dev).
create user dev_user with password 'senha000';
grant select, insert, update on vendas to dev_user;
grant select, insert, update on produtos to dev_user;
----------------------

----------13----------
-- CORREÇÃO: o enunciado pede admin_user (o arquivo original criou usuario_admin).
create user admin_user with password 'senha999';
grant all privileges on vendas to admin_user;
grant all privileges on produtos to admin_user;
grant all privileges on clientes to admin_user;
grant create on schema public to admin_user;
----------------------

----------REVOKE----------

----------14----------
revoke select on produtos from analista;
----------------------

----------15----------
revoke all privileges on produtos from editor;
----------------------

----------16----------
-- CORREÇÃO: a tabela categorias não existia em nenhum ponto da atividade (o revoke falharia com
-- 'relation "categorias" does not exist'). Ela é criada aqui para o item fazer sentido.
create table categorias (
	id serial primary key,
	nome varchar (50)
);
insert into categorias (nome) values ('Informática'), ('Papelaria');
grant select on categorias to analista;

revoke select on categorias from analista;

-- Acessando como analista (SET ROLE faz o papel de uma conexão com esse usuário):
-- (o DO captura o erro esperado para o script continuar; um SELECT direto pararia a execução)
set role analista;
do $$
begin
	perform * from categorias;
exception when insufficient_privilege then
	raise notice 'Erro esperado: % (SQLSTATE %)', sqlerrm, sqlstate;
end $$;
-- Erro esperado:
-- ERROR: permission denied for table categorias
reset role;
----------------------

----------17----------
revoke select, insert, update on vendas from dev_user;
revoke select, insert, update on produtos from dev_user;
----------------------

----------18----------
revoke delete on vendas from admin_user;
revoke delete on produtos from admin_user;
revoke delete on clientes from admin_user;
----------------------