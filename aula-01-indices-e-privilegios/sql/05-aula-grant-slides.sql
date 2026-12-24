-- Aula 01 - Demonstração dos slides de GRANT e REVOKE (usuario_teste)
-- Banco: aula_grant   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Nos slides, a demonstração alterna entre duas conexões no pgAdmin (o superusuário postgres e
-- o usuario_teste). Aqui, o SET ROLE faz o papel da segunda conexão, e o script roda de uma vez.
-- A senha do usuario_teste é apenas de demonstração (os slides mostram outra; ela não é repetida aqui).

do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'usuario_teste') then
        create user usuario_teste with password 'senha_demo_usuario_teste';
    end if;
end $$;

-- Passos 1 e 2 dos slides: tabelas relacionadas, 5 categorias e 5 produtos
drop table if exists products, categories;

create table categories (
    id serial primary key,
    name varchar(50)
);

create table products (
    id serial primary key,
    description varchar(50),
    categorie_id integer references categories(id)
);

insert into categories (name) values
('Tecnologia'), ('Finanças'), ('Saúde e Bem-Estar'), ('Educação'), ('Entretenimento');

insert into products (description, categorie_id) values
('Notebook Dell Inspiron', 1),
('Planilha de Controle Financeiro', 2),
('Suplemento Vitamínico', 3),
('Curso de Inglês Online', 4),
('Fone de Ouvido Bluetooth', 5);

-- O usuario_teste precisa poder conectar e enxergar o schema; o restante é negado de propósito
grant connect on database aula_grant to usuario_teste;
grant usage on schema public to usuario_teste;

create or replace procedure tentar(comando text) language plpgsql as $$
begin
    execute comando;
    raise notice 'OK      : %', comando;
exception when others then
    raise notice 'NEGADO  : %  -> %', comando, sqlerrm;
end $$;
grant execute on procedure tentar(text) to usuario_teste;

-- Passo 8: sem permissão nenhuma, o SELECT falha (42501)
set role usuario_teste;
call tentar('select * from categories');
reset role;

-- Passo 9: dar permissão de consulta em categories
grant select on categories to usuario_teste;

-- Passo 10: o SELECT passa; o INSERT em products ainda falha
set role usuario_teste;
call tentar('select * from categories');
call tentar($$insert into products (description, categorie_id) values ('Mouse', 1)$$);
reset role;

-- Passo 11: dar permissão de escrita em products (e na sequence do serial)
grant select, insert, update on products to usuario_teste;
grant usage, select on sequence products_id_seq to usuario_teste;

-- Passo 12: o INSERT passa
set role usuario_teste;
call tentar($$insert into products (description, categorie_id) values ('Mouse', 1)$$);
reset role;

-- Passo 13: retirar todas as permissões
revoke all privileges on categories from usuario_teste;
revoke all privileges on products from usuario_teste;

-- Passo 14: consulta e insert voltam a ser negados
set role usuario_teste;
call tentar('select * from categories');
call tentar($$insert into products (description, categorie_id) values ('Teclado', 1)$$);
reset role;

-- Verificação dos privilégios (query dos slides): não deve restar nenhuma linha para o usuario_teste
select grantee, privilege_type
from information_schema.role_table_grants
where table_name in ('categories', 'products') and grantee = 'usuario_teste';

drop procedure tentar(text);
