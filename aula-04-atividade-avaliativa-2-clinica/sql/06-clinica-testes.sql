-- Aula 04 - Clínica - Teste das 4 funções e das permissões do gestor
-- Banco: clinica_bd2   (execute depois do 05-clinica-carga-completa.sql; sem ele, as funções rodam
-- com os 3 atendimentos do arquivo do grupo)
--
-- Substitui os "prints" que o enunciado pede: cada consulta mostra o retorno da função.
-- No pgAdmin, execute cada SELECT sozinho.

-- 1) Quantidade de clientes (pacientes) por cidade
select * from clientes_por_cidade() order by cidade;

-- 2) Valor total agrupado por exame
select * from valor_total_por_exame() order by exame;

-- 3) Valor total agrupado por cidade
select * from valor_total_por_cidade() order by cidade;

-- 4) Resultado dos exames de um atendimento (o número do atendimento é o parâmetro)
select * from resultado_por_atendimento(1);
select * from resultado_por_atendimento(8);

-- Conferência: os totais das funções somam o mesmo valor que a tabela exame
select (select sum(total) from valor_total_por_exame())  as soma_por_exame,
       (select sum(total) from valor_total_por_cidade()) as soma_por_cidade,
       (select sum(preco) from exame)                    as soma_da_tabela;

-- ===============================================================
-- O gestor lê (e só lê)
-- ===============================================================
create or replace procedure tentar(comando text) language plpgsql as $$
begin
    execute comando;
    raise notice 'OK      : %', comando;
exception when others then
    raise notice 'NEGADO  : %  ->  %', comando, sqlerrm;
end $$;
grant execute on procedure tentar(text) to gestor_clinica;

set role gestor_clinica;
call tentar('select * from clientes_por_cidade()');
call tentar('select * from valor_total_por_exame()');
call tentar('select * from valor_total_por_cidade()');
call tentar('select * from resultado_por_atendimento(1)');
call tentar('select * from paciente');                                       -- leitura direta: permitida
call tentar($$insert into paciente (nome) values ('Teste')$$);               -- escrita: negada
call tentar($$update exame set preco = 0$$);                                 -- negada
call tentar('delete from atendimento');                                      -- negada
reset role;

drop procedure tentar(text);
