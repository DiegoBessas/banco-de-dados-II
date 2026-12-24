-- Aula 02 - Lista de exercícios: IF em funções PL/pgSQL (par ou ímpar, maior de idade, temperatura,
-- mais de uma palavra, nota e senha)
-- Banco: atividade_funcoes   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
-- Mesma resolução de ../resolucao/lista_exercicios_if_plpgsql.sql (já corrigida).

----------01----------
CREATE OR REPLACE FUNCTION par_ou_impar(n integer)
RETURNS text 
LANGUAGE plpgsql AS $$
DECLARE 
	resultado text;
BEGIN
	IF (n % 2 = 0) THEN 
		resultado := 'par';
	ELSE
		resultado := 'impar';
	END IF;
	RETURN resultado;
END;
$$;
----------------------

----------02----------
create or replace function maior_idade (idade integer)
returns boolean
language plpgsql as $$
declare
	resultado boolean;
begin
	if idade >= 18 then
		resultado := true;
	else
		resultado := false;
	end if;
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------03----------
-- CORREÇÃO: o enunciado pede os textos 'frio', 'agradavel' e 'quente' (o arquivo original devolvia 'Frio',
-- 'Agradável' e 'Quente'). As faixas (abaixo de 15, até 25, acima) não estão no enunciado e foram mantidas.
create or replace function classificar_temp (t numeric)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	if t < 15 then
		resultado := 'frio';
	elsif t <= 25 then
		resultado := 'agradavel';
	else
		resultado := 'quente';
	end if;
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------04----------
create or replace function mais_de_uma_palavra (txt text)
returns boolean
language plpgsql as $$
declare
	resultado boolean;
begin
	if txt like '% %' then
		resultado := True;
	else
		resultado := False;
	end if;
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------05----------
-- CORREÇÃO: o enunciado pede 'reprovado', 'regular' ou 'excelente' (o arquivo original devolvia
-- 'Reprovado', 'Regular' e 'Aprovado'). As faixas (abaixo de 6, até 8, acima) foram mantidas.
create or replace function avaliar_nota (n numeric)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	if n < 6 then
		resultado := 'reprovado';
	elsif n <=8 then
		resultado := 'regular';
	else
		resultado := 'excelente';
	end if;
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------06----------
create or replace function validar_senha (senha text)
returns boolean
language plpgsql as $$
declare
	resultado boolean;
begin
	if length (senha) >= 6 then
		resultado := True;
	else
		resultado := False;
	end if;
	return resultado;
end;
$$;   -- CORREÇÃO: faltava o ponto e vírgula
----------------------

----------TESTES (acrescentados)----------
select par_ou_impar (7);              -- impar
select maior_idade (18);              -- true
select classificar_temp (30);         -- quente
select mais_de_uma_palavra ('Nova Serrana');   -- true
select avaliar_nota (9);              -- excelente
select validar_senha ('abc123');      -- true
