-- Aula 02 - Os 8 exercícios dos slides (funções sobre a tabela produtos)
-- Banco: exercicios_funcoes   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Mesma resolução de ../resolucao/exercicios_aula_funcoes.sql (que já estava correta), com um
-- "drop table if exists" no início, para o script poder ser repetido. Atenção à ORDEM: as funções
-- dos exercícios 4, 7 e 8 alteram a tabela (zerar o estoque do Mouse, reajustar 10% e calcular
-- preco_total), e os exercícios seguintes enxergam o resultado dessas alterações.

drop table if exists produtos;

CREATE TABLE produtos (
	id SERIAL PRIMARY KEY,
	nome TEXT,preco NUMERIC,
	estoque INTEGER,
	preco_total NUMERIC);
	
INSERT INTO produtos (nome, preco, estoque) VALUES
('Teclado', 100.00, 15),
('Mouse', 50.00, 30),
('Monitor', 900.00, 5),
('Notebook', 3500.00, 3);

----------01----------
create or replace function dobrar_valor(n integer)
returns integer as $$
begin
    return n * 2;
end;
$$ language plpgsql;

select dobrar_valor(5);
----------------------

----------02----------
create or replace function boas_vindas(nome text)
returns text as $$
begin
    return 'Olá, ' || nome || '! Seja bem-vindo(a)!';
end;
$$ language plpgsql;

select boas_vindas('Diego');
----------------------

----------03----------
create or replace function converter_reais_para_dolar(valor numeric)
returns numeric as $$
declare
    taxa numeric := 5.0;
begin
    return valor / taxa;
end;
$$ language plpgsql;

select converter_reais_para_dolar(50);
----------------------

----------04----------
create or replace function zerar_estoque(id_produto integer)
returns void as $$
begin
    update produtos set estoque = 0 where id = id_produto;
end;
$$ language plpgsql;

select zerar_estoque(2);
----------------------

----------05----------
create or replace function avaliar_estoque(id_produto integer)
returns text as $$
declare
    qtd integer;
begin
    select estoque into qtd from produtos where id = id_produto;

    if qtd > 5 then
        return 'Estoque OK';
    else
        return 'Estoque Baixo';
    end if;
end;
$$ language plpgsql;

select avaliar_estoque(3);
----------------------

----------06----------
create or replace function listar_produtos_estoque_baixo()
returns table(id integer, nome text, estoque integer) as $$
begin
    return query
    select p.id, p.nome, p.estoque
    from produtos p
    where p.estoque <= 5;
end;
$$ language plpgsql;

select * from listar_produtos_estoque_baixo();
----------------------

----------07----------
create or replace function reajustar_preco(porcentagem numeric)
returns void as $$
begin
    update produtos
    set preco = preco + (preco * porcentagem / 100);
end;
$$ language plpgsql;

select reajustar_preco(10);
----------------------

----------08----------
create or replace function calcular_preco_total()
returns void as $$
begin
    update produtos
    set preco_total = preco * estoque;
end;
$$ language plpgsql;

select calcular_preco_total();
----------------------