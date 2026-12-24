-- Aula 03 - Urna eletrônica - Parte 4: índices
-- Banco: urna_eletronica   (execute depois do 02-funcoes.sql)
--
-- Os índices são os pedidos no enunciado. O índice de id_eleitor também serve à chave estrangeira.

-- Índice para busca por eleitor na tabela de votos
create index idx_votos_eleitor on votos(id_eleitor);

-- Índice para busca por candidato na tabela de votos
create index idx_votos_candidato on votos(id_candidato);

-- Índice para busca por data e hora do voto
create index idx_votos_data_hora on votos(data_hora);

-- Com poucos votos o planejador ignora os índices e faz Seq Scan (a tabela cabe em uma página).
-- Para analisar o desempenho com muitos votos, veja o 06-explain-com-muitos-votos.sql.
explain analyze select count(*) from votos where id_candidato = 1;
