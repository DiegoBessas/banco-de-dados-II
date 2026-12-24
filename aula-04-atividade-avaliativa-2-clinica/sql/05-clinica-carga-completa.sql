-- Aula 04 - Clínica - Carga completa dos 30 atendimentos da planilha  (ACRESCENTADO NESTE REPOSITÓRIO)
-- Banco: clinica_bd2   (execute depois do 04-clinica-gestor.sql)
--
-- O arquivo entregue pelo grupo inseriu 3 dos 30 atendimentos. Este script insere os 27 restantes
-- (atendimentos 4 a 30, com 54 exames), a partir dos mesmos dados da planilha, para que as funções do gestor
-- trabalhem com a clínica inteira. NÃO faz parte do que o grupo entregou; pode ser ignorado.
--
-- Como funciona: a planilha original (denormalizada, 1 linha por atendimento, com Exame1/Exame2) é carregada
-- em uma tabela temporária e então "desmontada" nas tabelas normalizadas por INSERT ... SELECT. É o caminho
-- inverso da normalização, e permite conferir no final que os totais batem com os da planilha.
--
-- Decisão de identidade do paciente: na planilha, o mesmo nome aparece com telefones e cidades diferentes
-- (Carlos Lima tem 6 combinações, Ana Souza tem 7; veja o README). Seguindo o cadastro do grupo,
-- cada NOME é um paciente, e o telefone e a cidade são os da tabela paciente (02-clinica-dados.sql).
--
-- O script pode ser repetido: ele remove antes os atendimentos 4 a 30 e seus exames.

delete from exame where atendimento_id > 3;
delete from atendimento where atendimento_id > 3;

create temp table planilha_bruta (
    atendimento_id integer,
    data date,
    paciente_nome text,
    paciente_telefone text,
    cidade text,
    medico text,
    exame1 text, resultado1 text, preco1 numeric(10,2),
    exame2 text, resultado2 text, preco2 numeric(10,2)
) on commit preserve rows;

insert into planilha_bruta values
(1, '2025-02-18', 'Carlos Lima', '31999990008', 'Contagem', 'Dr. Renato', 'Glicose', 'Alterado', 169, 'Hemograma', 'Normal', 107),
(2, '2025-02-06', 'João Martins', '31999990002', 'Nova Serrana', 'Dr. Henrique', 'Raio-X', 'Normal', 311, 'Ultrassom', 'Normal', 328),
(3, '2025-05-16', 'Fernanda Alves', '31999990003', 'Divinópolis', 'Dr. Henrique', 'Raio-X', 'Normal', 190, 'Colesterol', 'Alterado', 241),
(4, '2025-03-06', 'Fernanda Alves', '31999990003', 'Divinópolis', 'Dr. Paula', 'Hemograma', 'Normal', 171, 'Colesterol', 'Alterado', 258),
(5, '2025-04-12', 'João Martins', '31999990005', 'Divinópolis', 'Dr. Camila', 'Raio-X', 'Normal', 272, 'Glicose', 'Alterado', 139),
(6, '2025-03-30', 'Ana Souza', '31999990005', 'Belo Horizonte', 'Dr. Paula', 'Colesterol', 'Alterado', 326, 'Raio-X', 'Normal', 137),
(7, '2025-02-26', 'Carlos Lima', '31999990007', 'Divinópolis', 'Dr. Paula', 'Hemograma', 'Alterado', 161, 'Colesterol', 'Normal', 213),
(8, '2025-06-19', 'João Martins', '31999990009', 'Betim', 'Dr. Henrique', 'Colesterol', 'Alterado', 357, 'Raio-X', 'Alterado', 347),
(9, '2025-06-17', 'Carlos Lima', '31999990009', 'Nova Serrana', 'Dr. Paula', 'Colesterol', 'Normal', 374, 'Ultrassom', 'Alterado', 397),
(10, '2025-03-11', 'Patricia Gomes', '31999990001', 'Belo Horizonte', 'Dr. Renato', 'Colesterol', 'Alterado', 359, 'Raio-X', 'Normal', 158),
(11, '2025-07-16', 'Patricia Gomes', '31999990005', 'Contagem', 'Dr. Paula', 'Ultrassom', 'Alterado', 299, 'Glicose', 'Normal', 304),
(12, '2025-06-01', 'João Martins', '31999990001', 'Nova Serrana', 'Dr. Camila', 'Ultrassom', 'Normal', 379, 'Colesterol', 'Normal', 288),
(13, '2025-02-04', 'Carlos Lima', '31999990009', 'Betim', 'Dr. Camila', 'Glicose', 'Alterado', 295, 'Raio-X', 'Alterado', 393),
(14, '2025-05-19', 'Fernanda Alves', '31999990008', 'Betim', 'Dr. Renato', 'Raio-X', 'Normal', 119, 'Glicose', 'Alterado', 221),
(15, '2025-03-25', 'Ana Souza', '31999990008', 'Contagem', 'Dr. Henrique', 'Raio-X', 'Normal', 248, 'Colesterol', 'Normal', 142),
(16, '2025-03-05', 'Ana Souza', '31999990002', 'Contagem', 'Dr. Henrique', 'Hemograma', 'Normal', 120, 'Raio-X', 'Alterado', 222),
(17, '2025-05-24', 'Patricia Gomes', '31999990004', 'Divinópolis', 'Dr. Camila', 'Hemograma', 'Normal', 89, 'Ultrassom', 'Normal', 253),
(18, '2025-05-23', 'Fernanda Alves', '31999990004', 'Nova Serrana', 'Dr. Henrique', 'Raio-X', 'Alterado', 301, 'Ultrassom', 'Alterado', 276),
(19, '2025-01-09', 'Patricia Gomes', '31999990004', 'Contagem', 'Dr. Paula', 'Ultrassom', 'Normal', 245, 'Hemograma', 'Alterado', 283),
(20, '2025-06-17', 'Ana Souza', '31999990001', 'Divinópolis', 'Dr. Paula', 'Ultrassom', 'Normal', 351, 'Raio-X', 'Alterado', 314),
(21, '2025-04-30', 'Carlos Lima', '31999990009', 'Nova Serrana', 'Dr. Paula', 'Glicose', 'Normal', 244, 'Raio-X', 'Normal', 374),
(22, '2025-04-03', 'Ana Souza', '31999990006', 'Betim', 'Dr. Camila', 'Hemograma', 'Alterado', 229, 'Glicose', 'Alterado', 341),
(23, '2025-06-03', 'Ana Souza', '31999990002', 'Belo Horizonte', 'Dr. Renato', 'Ultrassom', 'Alterado', 276, 'Glicose', 'Normal', 86),
(24, '2025-01-20', 'Ana Souza', '31999990003', 'Contagem', 'Dr. Henrique', 'Raio-X', 'Normal', 202, 'Colesterol', 'Normal', 279),
(25, '2025-01-24', 'Fernanda Alves', '31999990005', 'Divinópolis', 'Dr. Renato', 'Raio-X', 'Normal', 371, 'Hemograma', 'Alterado', 163),
(26, '2025-05-07', 'João Martins', '31999990008', 'Betim', 'Dr. Camila', 'Colesterol', 'Normal', 269, 'Glicose', 'Normal', 315),
(27, '2025-04-27', 'Carlos Lima', '31999990001', 'Nova Serrana', 'Dr. Paula', 'Hemograma', 'Normal', 127, 'Colesterol', 'Normal', 232),
(28, '2025-02-26', 'Fernanda Alves', '31999990001', 'Belo Horizonte', 'Dr. Renato', 'Glicose', 'Normal', 126, 'Hemograma', 'Normal', 302),
(29, '2025-01-05', 'Carlos Lima', '31999990006', 'Nova Serrana', 'Dr. Renato', 'Hemograma', 'Alterado', 97, 'Raio-X', 'Normal', 295),
(30, '2025-05-06', 'Fernanda Alves', '31999990001', 'Belo Horizonte', 'Dr. Renato', 'Glicose', 'Normal', 195, 'Ultrassom', 'Normal', 271);

-- Atendimentos 4 a 30 (os ids são os da planilha)
insert into atendimento (atendimento_id, data, paciente_id, medico_id)
select b.atendimento_id, b.data, p.paciente_id, m.medico_id
from planilha_bruta b
join paciente p on p.nome = b.paciente_nome
join medico m on m.nome = b.medico
where b.atendimento_id > 3
order by b.atendimento_id;

-- Como os ids foram informados à mão, avança a sequência do serial para o próximo INSERT não repetir um id
select setval(pg_get_serial_sequence('atendimento', 'atendimento_id'), (select max(atendimento_id) from atendimento));

-- Exames: cada linha da planilha vira 2 linhas (Exame1 e Exame2)
insert into exame (atendimento_id, tipo_exame_id, resultado, preco)
select b.atendimento_id, t.tipo_exame_id, x.resultado, x.preco
from planilha_bruta b
cross join lateral (values (1, b.exame1, b.resultado1, b.preco1),
                           (2, b.exame2, b.resultado2, b.preco2)) as x(ordem, exame, resultado, preco)
join tipo_exame t on t.nome = x.exame
where b.atendimento_id > 3
order by b.atendimento_id, x.ordem;

-- Conferência: o banco normalizado tem de somar o mesmo que a planilha
select (select count(*) from planilha_bruta)                   as atendimentos_planilha,
       (select count(*) from atendimento)                      as atendimentos_banco,
       (select count(*) from planilha_bruta) * 2               as exames_planilha,
       (select count(*) from exame)                            as exames_banco,
       (select sum(preco1 + preco2) from planilha_bruta)       as total_planilha,
       (select sum(preco) from exame)                          as total_banco;

drop table planilha_bruta;
