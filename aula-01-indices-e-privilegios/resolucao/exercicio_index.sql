----------EXERCÍCIO 01----------
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    cidade VARCHAR(100),
    telefone VARCHAR(15),
    email VARCHAR(100)
);
--------------------------------

----------EXERCÍCIO 02----------
-- Gerar 100.000 clientes falsos: ../python/gerar_clientes_fake.py (ou o script SQL ../sql/02-exercicio-clientes-100k.sql)
--------------------------------

----------EXERCÍCIO 03----------
-- O slide pede:  WHERE lower(nome) = '%pedro%'  (o '=' trata o % como um caractere comum e devolve 0 linhas).
-- Feito na aula: LIKE '%pedro%'.
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';
--------------------------------

----------EXERCÍCIO 04----------
CREATE INDEX idx_nome_lower ON clientes (LOWER(nome));
--------------------------------

----------EXERCÍCIO 05 E 06----------
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';
-- CORREÇÃO (observação): o plano continua sendo Seq Scan. Um índice B-Tree não atende LIKE com o
-- curinga no INÍCIO ('%pedro%'). O índice funcional é usado na igualdade e no prefixo:
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) = 'pedro silva';
-- Para "contém", use o índice GIN com pg_trgm:
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_nome_lower_trgm ON clientes USING gin (LOWER(nome) gin_trgm_ops);
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';   -- Bitmap Index Scan
--------------------------------