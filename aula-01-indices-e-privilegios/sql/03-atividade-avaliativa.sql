-- Aula 01 - Atividade avaliativa: índices e gerenciamento de privilégios (18 itens)
-- Banco: atividade_bd   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Este é o arquivo feito na aula, com as correções listadas no README da aula
-- (a versão original está em ../resolucao-original/). Os usuários criados aqui são cadastrados no
-- servidor inteiro (não só neste banco); as senhas são apenas de demonstração, para laboratório.
-- O script roda inteiro e pode ser repetido.

-- Usuários podem já existir de uma execução anterior: cria só se não existir.
do $$
declare u text;
begin
    foreach u in array array['analista', 'editor', 'gestor', 'dev_user', 'admin_user'] loop
        if not exists (select 1 from pg_roles where rolname = u) then
            execute format('create user %I with password %L', u, 'senha_demo_' || u);
        end if;
    end loop;
end $$;

drop table if exists vendas, clientes, produtos, categorias cascade;

-- ===============================================================
-- ÍNDICES
-- ===============================================================

-- Item 1: criar o banco atividade_bd  ->  feito no 00-criar-bancos.sql

-- Item 2: tabela vendas e índice B-Tree em data_venda
create table vendas (
    id serial primary key,
    cliente_id integer,
    data_venda date,
    valor numeric(14,2)
);

create index idx_data on vendas (data_venda);

-- Item 3: índice HASH em cliente_id, para buscas exatas
-- (no arquivo original faltava "using hash": o índice criado era um B-Tree comum)
create index idx_cliente_id_hash on vendas using hash (cliente_id);

-- Dados de apoio: 1.000 vendas de 200 clientes, ao longo de 2026
insert into vendas (cliente_id, data_venda, valor)
select 1 + (g % 200),
       date '2026-01-01' + (g % 365),
       round((10 + random() * 990)::numeric, 2)
from generate_series(1, 1000) g;

-- Item 4: tabela clientes
create table clientes (
    id serial primary key,
    nome varchar(100),
    telefone varchar(15),
    cidade varchar(100)
);

insert into clientes (nome, telefone, cidade) values
('Mariana', '34999999999', 'Nova Serrana'),
('Carlos',  '34988888888', 'Belo Horizonte'),
('Ana',     '34977777777', 'Divinópolis');

-- Item 5: índice funcional para  SELECT * FROM clientes WHERE LOWER(nome) = 'mariana'
create index idx_nome_lower on clientes (lower(nome));
-- Por que melhora: sem ele, o banco aplica LOWER() ao nome de CADA linha para só então comparar
-- (varredura da tabela inteira). O índice funcional guarda, já ordenado, o resultado de
-- LOWER(nome); a busca por 'mariana' vira uma consulta direta na árvore do índice.

-- Item 6: tabela produtos
create table produtos (
    id serial primary key,
    descricao varchar(100),
    preco numeric(10,2)
);

-- Item 7: índice parcial (só preco > 100) e 1.000 registros, com preços menores e maiores que 100,00
-- (950 produtos de 1,00 a 99,99 e 50 produtos de 100,01 a 5.000,00)
create index idx_parcial on produtos (preco) where preco > 100;

insert into produtos (descricao, preco)
select 'Produto ' || g,
       case when g <= 950 then round((1 + random() * 98.99)::numeric, 2)
            else round((100.01 + random() * 4899.99)::numeric, 2) end
from generate_series(1, 1000) g;

analyze vendas;
analyze clientes;
analyze produtos;

-- Item 8: EXPLAIN ANALYZE com o índice recém-criado
-- Compare o plano e o custo: Seq Scan (sem usar o índice) x Index/Bitmap Scan (usando).
-- Para ver o "antes", desligue o uso de índices só nesta sessão:
set enable_indexscan = off;
set enable_bitmapscan = off;
explain analyze select * from produtos where preco > 100;          -- Seq Scan (planejador impedido de usar o índice)
reset enable_indexscan;
reset enable_bitmapscan;
explain analyze select * from produtos where preco > 100;          -- com o índice parcial
explain analyze select * from produtos where preco > 4000;         -- mais seletiva: o índice parcial vence com folga
explain analyze select * from produtos where preco < 50;           -- fora do filtro do índice parcial: Seq Scan

-- ===============================================================
-- GRANT
-- ===============================================================

-- Item 9: analista -> SELECT somente em produtos
grant select on produtos to analista;

-- Item 10: editor -> SELECT, INSERT e UPDATE em produtos
grant select, insert, update on produtos to editor;

-- Item 11: gestor -> SELECT em clientes
grant select on clientes to gestor;

-- Item 12: dev_user -> SELECT, INSERT e UPDATE em vendas e produtos
-- (o arquivo original usou o nome usuario_dev; o enunciado pede dev_user)
grant select, insert, update on vendas, produtos to dev_user;

-- Item 13: admin_user -> permissão total nas tabelas e também criar novas tabelas
-- (o arquivo original usou o nome usuario_admin; o enunciado pede admin_user)
grant all privileges on vendas, produtos, clientes to admin_user;
grant create on schema public to admin_user;
-- Observação: ALL PRIVILEGES em tabelas não inclui as sequences (serial); para o admin_user
-- inserir linhas é preciso também:
grant usage, select on all sequences in schema public to admin_user;
-- (idem para o editor e o dev_user, que fazem INSERT)
grant usage, select on all sequences in schema public to editor, dev_user;

-- Conferência: quem pode o quê em cada tabela
select grantee, table_name, string_agg(privilege_type, ', ' order by privilege_type) as privilegios
from information_schema.role_table_grants
where table_schema = 'public'
  and grantee in ('analista', 'editor', 'gestor', 'dev_user', 'admin_user')
group by grantee, table_name
order by grantee, table_name;

-- ===============================================================
-- REVOKE
-- ===============================================================

-- Item 14: tirar do analista o SELECT em produtos
revoke select on produtos from analista;

-- Item 15: tirar todas as permissões do editor em produtos
revoke all privileges on produtos from editor;

-- Item 16: o enunciado fala em "categorias", tabela que a atividade não cria.
-- Para o exercício fazer sentido, ela é criada aqui, o analista recebe SELECT e depois perde.
create table categorias (
    id serial primary key,
    nome varchar(50)
);
insert into categorias (nome) values ('Informática'), ('Papelaria');
grant select on categorias to analista;
revoke select on categorias from analista;

-- Acessando como analista: o SELECT falha. O SET ROLE troca o usuário da sessão
-- (equivale a conectar com o analista); o DO captura o erro para o script continuar.
set role analista;
do $$
begin
    perform * from categorias;
exception when insufficient_privilege then
    raise notice 'Erro esperado: % (SQLSTATE %)', sqlerrm, sqlstate;
end $$;
reset role;

-- Item 17: tirar do dev_user SELECT, INSERT e UPDATE em vendas e produtos
revoke select, insert, update on vendas, produtos from dev_user;

-- Item 18: tirar do admin_user o DELETE
revoke delete on vendas, produtos, clientes from admin_user;

-- Conferência final
select grantee, table_name, string_agg(privilege_type, ', ' order by privilege_type) as privilegios
from information_schema.role_table_grants
where table_schema = 'public'
  and grantee in ('analista', 'editor', 'gestor', 'dev_user', 'admin_user')
group by grantee, table_name
order by grantee, table_name;
