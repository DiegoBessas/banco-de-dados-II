-- Aula 01 - Índices
-- Exemplos dos slides: B-Tree, Hash, composto, parcial, funcional e EXPLAIN ANALYZE.
-- Banco: aula_indices   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Os slides citam a tabela "produtos" sem mostrar os dados; aqui ela é criada com
-- 100.000 linhas geradas por generate_series, para o planejador ter motivo de usar índice.
-- O script roda inteiro e pode ser repetido. No pgAdmin, execute cada EXPLAIN sozinho.

drop table if exists produtos;

create table produtos (
    id serial primary key,
    nome varchar(100) not null,
    preco numeric(10,2) not null
);

-- 100.000 produtos: nomes "Produto 1" ... "Produto 100000" e preços de 1,00 a 1000,00
insert into produtos (nome, preco)
select 'Produto ' || g, round((1 + random() * 999)::numeric, 2)
from generate_series(1, 100000) g;

-- 2% dos produtos passam a ter preço bem alto: assim "preco > 100" não é a tabela quase toda
-- e o índice parcial mais abaixo tem um subconjunto pequeno para indexar.
update produtos set preco = round((2000 + random() * 8000)::numeric, 2) where id % 50 = 0;
update produtos set preco = round((1 + random() * 99)::numeric, 2) where id % 50 <> 0 and preco > 100;

analyze produtos;

-- ===============================================================
-- 0) Sem índice nenhum: o PostgreSQL varre a tabela inteira (Seq Scan)
-- ===============================================================
explain analyze select * from produtos where nome = 'Produto 50000';

-- ===============================================================
-- 1) B-Tree (tipo padrão): igualdade e intervalos
-- ===============================================================
create index idx_nome on produtos (nome);
analyze produtos;
explain analyze select * from produtos where nome = 'Produto 50000';            -- Index Scan
explain analyze select * from produtos where nome >= 'Produto 9999' and nome < 'Produto 99999';

-- ===============================================================
-- 2) Hash: só serve para igualdade (=)
-- ===============================================================
create index idx_preco_hash on produtos using hash (preco);
analyze produtos;
explain analyze select * from produtos where preco = 3500.00;                   -- pode usar o hash
explain analyze select * from produtos where preco > 9000;                      -- hash não atende intervalo

-- ===============================================================
-- 3) Índice composto: mais de uma coluna (a ordem das colunas importa)
-- ===============================================================
create index idx_nome_preco on produtos (nome, preco);
analyze produtos;
explain analyze select * from produtos where nome = 'Produto 50000' and preco > 0;

-- ===============================================================
-- 4) Índice parcial: indexa só um subconjunto da tabela
--    (no slide: WHERE preco > 100; o índice fica bem menor que o da tabela inteira)
-- ===============================================================
create index idx_parcial on produtos (preco) where preco > 100;
analyze produtos;
explain analyze select * from produtos where preco > 5000;                      -- usa o parcial
explain analyze select * from produtos where preco < 50;                        -- fora do filtro: não pode usar o parcial

-- ===============================================================
-- 5) Índice funcional: indexa o resultado de uma expressão
-- ===============================================================
create index idx_nome_lower on produtos (lower(nome));
analyze produtos;
explain analyze select * from produtos where lower(nome) = 'produto 50000';     -- usa o funcional
explain analyze select * from produtos where nome = 'Produto 50000';            -- continua usando idx_nome

-- Tamanho de cada índice (o parcial é o menor)
select indexrelid::regclass as indice, pg_size_pretty(pg_relation_size(indexrelid)) as tamanho
from pg_index
where indrelid = 'produtos'::regclass
order by pg_relation_size(indexrelid) desc;
