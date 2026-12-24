-- Aula 01 - Prática de privilégios com Python (arquivos ../python/cadastro.py e ../python/crud.py)
-- Banco: bd2_aula2   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Nas aulas, os programas Python se conectavam com o usuário "dante", e a turma ia concedendo e
-- retirando permissões para ver cada opção do CRUD passar a falhar. Este script prepara o cenário:
-- cria a tabela clientes e o usuário dante, sem nenhuma permissão além de conectar.
-- A senha abaixo é só de demonstração; é a que você deve informar na variável PGPASSWORD.

do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'dante') then
        create user dante with password 'senha_demo_dante';
    end if;
end $$;

drop table if exists clientes;
create table clientes (
    id serial primary key,
    nome varchar(100) not null,
    telefone varchar(15) not null
);

grant connect on database bd2_aula2 to dante;
grant usage on schema public to dante;
-- Sem nenhum GRANT em clientes: todas as opções do CRUD falham com "permission denied for table clientes".

-- Conceda aos poucos e rode o crud.py a cada passo:
-- grant select on clientes to dante;                                   -- opção 2 (listar) passa
-- grant insert on clientes to dante;  grant usage, select on sequence clientes_id_seq to dante;   -- opção 1 (criar) passa
-- grant update on clientes to dante;                                   -- opção 3 (atualizar) passa
-- grant delete on clientes to dante;                                   -- opção 4 (deletar) passa
-- (atualizar e deletar com WHERE id = ... também precisam de SELECT para ler a linha)
-- revoke all on clientes from dante;                                   -- volta tudo a falhar

-- Conferência rápida, sem sair do SQL (o dante tenta cada comando):
create or replace procedure tentar(comando text) language plpgsql as $$
begin
    execute comando;
    raise notice 'OK      : %', comando;
exception when others then
    raise notice 'NEGADO  : %  -> %', comando, sqlerrm;
end $$;
grant execute on procedure tentar(text) to dante;

set role dante;
call tentar('select * from clientes');
call tentar($$insert into clientes (nome, telefone) values ('Teste', '37999990000')$$);
reset role;

grant select, insert on clientes to dante;
grant usage, select on sequence clientes_id_seq to dante;

set role dante;
call tentar('select * from clientes');
call tentar($$insert into clientes (nome, telefone) values ('Teste', '37999990000')$$);
call tentar($$delete from clientes where nome = 'Teste'$$);       -- ainda negado: sem DELETE
reset role;

drop procedure tentar(text);
revoke all on clientes from dante;
