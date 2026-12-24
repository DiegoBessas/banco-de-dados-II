-- Aula 01 - Exercício: privilégios para uma empresa de software
-- Banco: empresa_db   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Cenário (slides): organizar o acesso a um banco PostgreSQL com três perfis:
--   admin_user -> administrador, controle total
--   dev_user   -> desenvolvedor: cria tabelas e insere/altera/exclui dados da tabela clientes
--   read_user  -> analista: só consulta a tabela clientes
--
-- O exercício 1 (criar o banco empresa_db) fica no 00-criar-bancos.sql. O arquivo feito na aula
-- (../resolucao-original/exercicio_privilegio.sql) começava no exercício 2.
-- Usuários são do servidor inteiro; as senhas são só de demonstração. O script pode ser repetido.

-- Exercício 2: criar os três usuários (se ainda não existirem)
do $$
declare u text;
begin
    foreach u in array array['admin_user', 'dev_user', 'read_user'] loop
        if not exists (select 1 from pg_roles where rolname = u) then
            execute format('create user %I with password %L', u, 'senha_demo_' || u);
        end if;
    end loop;
end $$;

-- Exercício 3: tabela clientes
drop table if exists clientes;
create table clientes (
    id serial primary key,
    name text not null,
    email text unique,
    phone text
);

insert into clientes (name, email, phone) values
('Maria Souza',  'maria@exemplo.com.br', '37 99999-0001'),
('João Pereira', 'joao@exemplo.com.br',  '37 99999-0002');

-- Exercício 4: permissões

-- admin_user: controle total
grant all privileges on database empresa_db to admin_user;
grant all privileges on schema public to admin_user;
grant all privileges on all tables in schema public to admin_user;
grant all privileges on all sequences in schema public to admin_user;

-- dev_user: conecta, cria objetos no schema public e faz CRUD em clientes
grant connect on database empresa_db to dev_user;
grant usage, create on schema public to dev_user;
grant select, insert, update, delete on table clientes to dev_user;
grant usage, select on sequence clientes_id_seq to dev_user;     -- necessário para o INSERT usar o serial

-- read_user: conecta e só consulta clientes
grant connect on database empresa_db to read_user;
grant usage on schema public to read_user;
grant select on table clientes to read_user;

-- ===============================================================
-- Verificação: cada usuário tenta o que pode e o que não pode.
-- (SET ROLE troca o usuário da sessão; o bloco DO captura o erro esperado)
-- ===============================================================
create or replace procedure tentar(comando text) language plpgsql as $$
begin
    execute comando;
    raise notice 'OK      : %', comando;
exception when others then
    raise notice 'NEGADO  : %  -> %', comando, sqlerrm;
end $$;

-- A procedure precisa ser executável pelos três usuários para o teste
grant execute on procedure tentar(text) to admin_user, dev_user, read_user;

set role read_user;
call tentar('select * from clientes');                                              -- OK
call tentar($$insert into clientes (name, email) values ('X', 'x@exemplo.com.br')$$); -- negado
reset role;

set role dev_user;
call tentar($$insert into clientes (name, email) values ('Ana Lima', 'ana@exemplo.com.br')$$);  -- OK
call tentar($$update clientes set phone = '37 99999-0003' where name = 'Ana Lima'$$);           -- OK
call tentar($$delete from clientes where name = 'Ana Lima'$$);                                  -- OK
call tentar('create table teste_dev (id int)');                                                 -- OK (CREATE no schema)
call tentar('drop table teste_dev');                                                            -- OK (é dono da tabela que criou)
reset role;

set role admin_user;
call tentar('create table teste_admin (id int)');   -- OK
call tentar('drop table teste_admin');              -- OK
reset role;

drop procedure tentar(text);
