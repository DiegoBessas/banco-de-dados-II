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
$$
----------------------

----------03----------
create or replace function classificar_temp (t numeric)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	if t < 15 then
		resultado := 'Frio';
	elsif t <= 25 then
		resultado := 'Agradável';
	else
		resultado := 'Quente';
	end if;
	return resultado;
end;
$$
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
$$
----------------------

----------05----------
create or replace function avaliar_nota (n numeric)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	if n < 6 then
		resultado := 'Reprovado';
	elsif n <=8 then
		resultado := 'Regular';
	else
		resultado := 'Aprovado';
	end if;
	return resultado;
end;
$$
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
$$
----------------------