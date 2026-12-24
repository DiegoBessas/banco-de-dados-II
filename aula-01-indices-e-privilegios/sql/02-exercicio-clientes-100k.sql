-- Aula 01 - Exercício dos slides: tabela de clientes com 100.000 registros e índice funcional
-- Banco: aula_clientes_100k   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
--
-- Enunciado (slides):
--   1. Criar a tabela clientes (id serial PK, nome, telefone, cidade).
--   2. Gerar 100.000 dados falsos (nas aulas, com um script Python; aqui, em SQL puro com
--      generate_series, para o script rodar sozinho. A versão em Python está em ../python/).
--   3. Consulta: explain analyze select * from clientes where lower(nome) = '%pedro%'
--   4. Criar o índice funcional:  create index idx_nome_lower on clientes (lower(nome))
--   5. Repetir a consulta do item 3.
--   6. Conferir com EXPLAIN ANALYZE se o índice está sendo usado.
--
-- O script roda inteiro e pode ser repetido.

drop table if exists clientes;

-- Item 1 (o exercício feito na aula tinha também a coluna email)
create table clientes (
    id serial primary key,
    nome varchar(100),
    telefone varchar(15),
    cidade varchar(100),
    email varchar(100)
);

-- Item 2: 100.000 clientes com nome, sobrenome e cidade sorteados de listas
-- (os valores sorteados ficam no subselect "t", calculado uma vez por linha)
insert into clientes (nome, telefone, cidade, email)
select
    t.nome || ' ' || t.sobrenome,
    '(' || (30 + (random() * 60)::int) || ') 9' || lpad((random() * 99999999)::int::text, 8, '0'),
    t.cidade,
    lower(t.nome) || '.' || lower(t.sobrenome) || t.g || '@exemplo.com.br'
from (
    select g,
           (array['Pedro','Maria','João','Ana','Lucas','Mariana','Carlos','Fernanda','Paulo','Juliana',
                  'Rafael','Beatriz','Gabriel','Camila','Felipe','Larissa','Bruno','Patrícia'])[1 + floor(random() * 18)::int] as nome,
           (array['Silva','Santos','Oliveira','Souza','Lima','Pereira','Costa','Almeida','Ribeiro','Martins',
                  'Carvalho','Gomes','Rocha','Dias','Barbosa','Moreira'])[1 + floor(random() * 16)::int] as sobrenome,
           (array['Nova Serrana','Belo Horizonte','Divinópolis','Pará de Minas','Contagem','Betim','Itaúna',
                  'Uberaba','Uberlândia','Montes Claros'])[1 + floor(random() * 10)::int] as cidade
    from generate_series(1, 100000) g
) t;

analyze clientes;
select count(*) as total_clientes from clientes;

-- ===============================================================
-- Item 3: a consulta EXATAMENTE como está no slide, sem índice
-- (o slide compara com '=' e usa o curinga %, que no '=' é um caractere comum:
--  a consulta devolve 0 linhas. Veja material/errata-slides.md)
-- ===============================================================
explain analyze select * from clientes where lower(nome) = '%pedro%';

-- Item 3, versão feita na aula: LIKE '%pedro%' (contém "pedro")
explain analyze select * from clientes where lower(nome) like '%pedro%';

-- ===============================================================
-- Item 4: índice funcional do slide
-- ===============================================================
create index idx_nome_lower on clientes (lower(nome));
analyze clientes;

-- ===============================================================
-- Itens 5 e 6: repetir as consultas e conferir se o índice foi usado
-- ===============================================================
-- (a) '=' com o curinga do slide: agora usa o índice (Index Scan), mas continua devolvendo 0 linhas
explain analyze select * from clientes where lower(nome) = '%pedro%';

-- (b) LIKE '%pedro%' (curinga no INÍCIO): o B-Tree NÃO ajuda; segue em Seq Scan
explain analyze select * from clientes where lower(nome) like '%pedro%';

-- (c) Igualdade de verdade: aqui o índice funcional brilha
explain analyze select * from clientes where lower(nome) = 'pedro silva';

-- ===============================================================
-- Complemento: como acelerar o "contém" (LIKE '%pedro%') — índice GIN com pg_trgm
-- (a extensão pg_trgm vem com o PostgreSQL; criá-la exige permissão de superusuário
--  ou que a extensão seja "trusted", o que vale para o PostgreSQL 13+)
-- ===============================================================
create extension if not exists pg_trgm;
create index idx_nome_lower_trgm on clientes using gin (lower(nome) gin_trgm_ops);
analyze clientes;
explain analyze select * from clientes where lower(nome) like '%pedro%';        -- Bitmap Index Scan

-- (d) Prefixo (LIKE 'pedro%'): o índice B-Tree comum só atende se o banco usar o collation "C";
--     em bancos com collation pt_BR ou en_US é preciso o índice com text_pattern_ops:
create index idx_nome_lower_prefixo on clientes (lower(nome) text_pattern_ops);
analyze clientes;
explain analyze select * from clientes where lower(nome) like 'pedro s%';
