-- Aula 02 - Exemplos dos slides: estrutura de uma função, tipos de retorno e controle de fluxo
-- Banco: aula_funcoes   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Os slides usam as tabelas produtos (com categoria_id) e pedidos sem criá-las, e citam funções
-- (dobro_valor, produtos_acima_do_preco) sem mostrar o código; aqui tudo isso é criado para os
-- exemplos rodarem. As diferenças em relação aos slides estão em ../material/errata-slides.md.
-- O script roda inteiro e pode ser repetido. No pgAdmin, execute cada SELECT sozinho.

drop table if exists produtos, pedidos, categorias cascade;

create table categorias (
    id serial primary key,
    nome text not null
);

-- Tabela de apoio dos slides, com a coluna categoria_id que o exemplo produtos_por_categoria usa
create table produtos (
    id serial primary key,
    nome text,
    preco numeric,
    estoque integer,
    preco_total numeric,
    categoria_id integer references categorias (id)
);

create table pedidos (
    id serial primary key,
    status text
);

insert into categorias (nome) values ('Periféricos'), ('Computadores');

insert into produtos (nome, preco, estoque, categoria_id) values
('Teclado', 100.00, 15, 1),
('Mouse', 50.00, 30, 1),
('Monitor', 900.00, 5, 1),
('Notebook', 3500.00, 3, 2);

insert into pedidos (status) values ('aberto'), ('aberto');

-- ===============================================================
-- Retorno único
-- ===============================================================
create or replace function somar(a integer, b integer)
returns integer as $$
begin
    return a + b;
end;
$$ language plpgsql;

select somar(2, 3);                                   -- 5

create or replace function saudacao(nome text)
returns text as $$
begin
    return 'Olá, ' || nome || '!';
end;
$$ language plpgsql;

select saudacao('Maria');                             -- Olá, Maria!

-- Os slides executam dobro_valor(5) sem mostrar o código
create or replace function dobro_valor(n integer)
returns integer as $$
begin
    return n * 2;
end;
$$ language plpgsql;

select dobro_valor(5);                                -- 10

-- ===============================================================
-- Retorno TABLE (várias linhas)
-- No slide: RETURNS TABLE(id INTEGER, nome VARCHAR, preco NUMERIC); como produtos.nome é TEXT,
-- o PostgreSQL recusa ("structure of query does not match function result type"). Corrigido: TEXT.
-- ===============================================================
create or replace function produtos_por_categoria(cat_id integer)
returns table(id integer, nome text, preco numeric) as $$
begin
    return query
    select p.id, p.nome, p.preco
    from produtos p
    where p.categoria_id = cat_id;
end;
$$ language plpgsql;

select * from produtos_por_categoria(1);              -- Teclado, Mouse e Monitor

-- Os slides executam produtos_acima_do_preco(1000) sem mostrar o código
create or replace function produtos_acima_do_preco(valor numeric)
returns table(id integer, nome text, preco numeric) as $$
begin
    return query
    select p.id, p.nome, p.preco
    from produtos p
    where p.preco > valor;
end;
$$ language plpgsql;

select * from produtos_acima_do_preco(1000);          -- Notebook

-- Os slides executam listar_produtos_estoque_baixo(); é o exercício 6 da aula
create or replace function listar_produtos_estoque_baixo()
returns table(id integer, nome text, estoque integer) as $$
begin
    return query
    select p.id, p.nome, p.estoque
    from produtos p
    where p.estoque <= 5;
end;
$$ language plpgsql;

select * from listar_produtos_estoque_baixo();        -- Monitor e Notebook

-- ===============================================================
-- VOID (sem retorno)
-- ===============================================================
create or replace function atualizar_status(id_pedido integer, novo_status text)
returns void as $$
begin
    update pedidos set status = novo_status where id = id_pedido;
end;
$$ language plpgsql;

select atualizar_status(1, 'fechado');
select * from pedidos order by id;                    -- o pedido 1 passa a "fechado"

-- ===============================================================
-- Controle de fluxo: IF, CASE e FOR
-- ===============================================================
create or replace function classificar_nota(nota numeric)
returns text as $$
begin
    if nota >= 7 then
        return 'Aprovado';
    elsif nota >= 5 then
        return 'Recuperação';
    else
        return 'Reprovado';
    end if;
end;
$$ language plpgsql;

select classificar_nota(7.5);                         -- Aprovado
select classificar_nota(5);                           -- Recuperação
select classificar_nota(3);                           -- Reprovado

create or replace function nota_mensagem(nota numeric)
returns text as $$
begin
    return case
        when nota >= 9 then 'Excelente'
        when nota >= 7 then 'Bom'
        when nota >= 5 then 'Regular'
        else 'Insuficiente'
    end;
end;
$$ language plpgsql;

select nota_mensagem(9.5), nota_mensagem(7), nota_mensagem(5), nota_mensagem(2);

create or replace function contar_pares(n integer)
returns integer as $$
declare
    i integer;
    total integer := 0;
begin
    for i in 1..n loop
        if i % 2 = 0 then
            total := total + 1;
        end if;
    end loop;
    return total;
end;
$$ language plpgsql;

select contar_pares(10);                              -- 5

-- ===============================================================
-- Onde ficam as funções? No catálogo do banco (e, no pgAdmin, em Schemas > public > Functions)
-- ===============================================================
select proname as funcao, pg_get_function_arguments(oid) as argumentos, pg_get_function_result(oid) as retorno
from pg_proc
where pronamespace = 'public'::regnamespace
order by proname;
