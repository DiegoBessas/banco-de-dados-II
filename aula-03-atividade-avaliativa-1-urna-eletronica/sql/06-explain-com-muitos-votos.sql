-- Aula 03 - Urna eletrônica - Parte 4 (continuação): EXPLAIN em consultas de contagem de votos,
-- agora com muitos votos, para os índices aparecerem de verdade no plano.
-- Banco: urna_eletronica   (execute depois do 04-usuarios-e-privilegios.sql)
--
-- Tudo acontece dentro de uma transação que termina em ROLLBACK: os 100.000 eleitores e votos de
-- teste (inseridos direto nas tabelas, só para a carga) desaparecem no final, e os dados dos
-- outros scripts não são alterados. Execute o script inteiro de uma vez (não selecione trechos).

begin;

insert into candidatos (nome, partido, curso)
select 'Candidato ' || g, 'Chapa ' || g, 'Curso ' || g from generate_series(101, 110) g;

insert into eleitores (nome, curso, votou)
select 'Eleitor ' || g, 'Curso', true from generate_series(1, 100000) g;

-- 100.000 votos distribuídos entre os 10 candidatos de teste, ao longo de um dia
insert into votos (id_eleitor, id_candidato, data_hora)
select e.id_eleitor,
       (select min(id_candidato) from candidatos where nome like 'Candidato%') + (e.id_eleitor % 10),
       timestamp '2026-05-10 08:00' + (e.id_eleitor % 36000) * interval '1 second'
from eleitores e
where e.nome like 'Eleitor %';

analyze votos;

-- Contagem dos votos de UM candidato (consulta do enunciado): usa idx_votos_candidato
explain analyze select count(*) from votos where id_candidato = (select min(id_candidato) from candidatos where nome like 'Candidato%');

-- Votos de UM eleitor: usa idx_votos_eleitor
explain analyze select * from votos where id_eleitor = 5000;

-- Votos num intervalo de horário: usa idx_votos_data_hora
explain analyze select count(*) from votos where data_hora between '2026-05-10 09:00' and '2026-05-10 09:05';

-- A função de apuração sobre a carga
explain analyze select total_votos_candidato((select min(id_candidato) from candidatos where nome like 'Candidato%'));

rollback;
