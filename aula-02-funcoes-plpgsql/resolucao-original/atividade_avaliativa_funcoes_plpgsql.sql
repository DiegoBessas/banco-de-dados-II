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
	resultado := upper (text);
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
$$
----------------------

----------06----------
create or replace function tamanho_texto (texto text)
returns text
language plpgsql as $$
declare
	resultado text;
begin
	resultado := length (text);
	return resultado;
end;
$$;
----------------------