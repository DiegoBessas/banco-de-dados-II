-- Aula 02 - Atividade avaliativa: 6 funções em PL/pgSQL (média, quadrado, Celsius para Fahrenheit,
-- maiúsculas, primeiro nome e tamanho do texto)
-- Banco: atividade_funcoes   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
-- Mesma resolução de ../resolucao/atividade_avaliativa_funcoes_plpgsql.sql (já corrigida).

----------01----------
CREATE OR REPLACE FUNCTION media(a numeric, b numeric)
RETURNS numeric
LANGUAGE plpgsql AS $$
DECLARE
	resultado numeric;
BEGIN
	resultado := (a + b) / 2;
	RETURN resultado;
END;
$$;
----------------------

----------02----------
create or replace function quadrado (a numeric)
returns numeric
language plpgsql as $$
declare
	resultado numeric;
begin
	resultado := a * a;
	return resultado;
end;
$$;
----------------------

----------03----------
create or replace function celsius_para_fahrenheit (c numeric)
returns numeric
language plpgsql as $$
declare
	resultado numeric;
begin
	resultado := c * 1.8 + 32;
	return resultado;
end;
$$;
----------------------

----------04----------
create or replace function maiusculas(txt text)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	-- CORREÇÃO: o argumento é a variável txt; "text" é o nome do tipo
	resultado := upper (txt);
    return resultado;
end;
$$;
----------------------

----------05----------
create or replace function primeiro_nome (nome text)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	resultado := split_part (nome, ' ', 1);
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------06----------
-- CORREÇÕES: o enunciado pede tamanho_texto(txt text) e o número de caracteres. O arquivo original
-- tinha o parâmetro "texto", retorno text e length (text) (o nome do tipo, e não da variável).
create or replace function tamanho_texto (txt text)
returns integer
language plpgsql as $$
declare
	resultado integer;
begin
	resultado := length (txt);
	return resultado;
end;
$$;
--------------------------------------------

----------TESTES (acrescentados)----------
select media (8, 6);                          -- 7.0
select quadrado (4);                          -- 16
select celsius_para_fahrenheit (100);         -- 212.0
select maiusculas ('banco de dados');         -- BANCO DE DADOS
select primeiro_nome ('Diego Bessas Silva');  -- Diego
select tamanho_texto ('PostgreSQL');          -- 10
