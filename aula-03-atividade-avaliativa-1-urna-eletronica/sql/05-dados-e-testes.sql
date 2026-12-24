-- Aula 03 - Urna eletrônica: dados de exemplo e testes de funcionamento e de privilégios
-- Banco: urna_eletronica   (execute depois do 04-usuarios-e-privilegios.sql)
--
-- Cadastra 5 eleitores e 3 candidatos, registra votos pela função e confere o que cada usuário
-- (mesario, analista e administrador) consegue ou não fazer. SET ROLE troca o usuário da sessão,
-- no lugar de conectar de novo. O script apaga os dados antes de começar, então pode ser repetido.

truncate votos, eleitores, candidatos restart identity cascade;

insert into candidatos (nome, partido, curso) values
('Ana Souza',     'Chapa Horizonte', 'Engenharia de Software'),
('Bruno Lima',    'Chapa Futuro',    'Administração'),
('Carla Mendes',  'Chapa União',     'Direito');

insert into eleitores (nome, curso) values
('Diego',    'Engenharia de Software'),
('Eduarda',  'Engenharia de Software'),
('Felipe',   'Administração'),
('Gabriela', 'Direito'),
('Hugo',     'Administração');

-- Procedimento auxiliar: executa um comando e mostra se foi permitido ou negado
create or replace procedure tentar(comando text) language plpgsql as $$
declare resultado text;
begin
    execute comando into resultado;
    raise notice 'OK      : %  ->  %', comando, resultado;
exception when others then
    raise notice 'NEGADO  : %  ->  %', comando, sqlerrm;
end $$;
grant execute on procedure tentar(text) to mesario, analista, administrador;

-- ===============================================================
-- Registro de votos pelo mesário (somente via função)
-- ===============================================================
set role mesario;
call tentar('select registrar_voto(1, 1)');      -- Voto confirmado com sucesso!
call tentar('select registrar_voto(2, 1)');
call tentar('select registrar_voto(3, 2)');
call tentar('select registrar_voto(4, 1)');
call tentar('select registrar_voto(1, 2)');      -- Erro: o eleitor já votou
call tentar('select registrar_voto(99, 1)');     -- Erro: eleitor não cadastrado
call tentar('select registrar_voto(5, 99)');     -- Erro: candidato não cadastrado
call tentar('select registrar_voto(5, 3)');      -- Voto confirmado (o eleitor 5 ainda não tinha votado)
reset role;

-- O que o mesário NÃO pode fazer
set role mesario;
call tentar($$insert into votos (id_eleitor, id_candidato) values (1, 1) returning 'voto direto'$$);  -- negado
call tentar('select count(*) from votos');                                                            -- negado (sem SELECT em votos)
call tentar($$update candidatos set nome = 'X' where id_candidato = 1 returning nome$$);              -- negado
call tentar($$delete from eleitores where id_eleitor = 1 returning nome$$);                           -- negado
call tentar('select count(*) from candidatos');                                                       -- OK (dados básicos)
reset role;

-- ===============================================================
-- Apuração pelo analista
-- ===============================================================
set role analista;
call tentar('select total_votos_candidato(1)');   -- 3
call tentar('select total_votos_candidato(2)');   -- 1
call tentar('select percentual_votos(1)');        -- 60.00
call tentar('select vencedor_eleicao()');         -- Ana Souza
call tentar('select registrar_voto(5, 1)');       -- negado: o analista não pode votar
call tentar('select count(*) from votos');        -- OK (SELECT em votos)
call tentar('select count(*) from eleitores');    -- negado
reset role;

-- ===============================================================
-- Administrador: acesso total
-- ===============================================================
set role administrador;
call tentar('select count(*) from eleitores');
call tentar($$insert into candidatos (nome, partido, curso) values ('Teste', 'Teste', 'Teste') returning nome$$);
call tentar($$delete from candidatos where nome = 'Teste' returning nome$$);
reset role;

-- Resultado final da apuração
select c.id_candidato, c.nome, total_votos_candidato(c.id_candidato) as votos, percentual_votos(c.id_candidato) as percentual
from candidatos c
order by votos desc, c.id_candidato;

drop procedure tentar(text);
