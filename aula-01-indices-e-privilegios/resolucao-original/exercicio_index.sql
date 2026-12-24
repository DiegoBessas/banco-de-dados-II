----------EXERCÍCIO 01----------
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100),
    cidade VARCHAR(100),
    telefone VARCHAR(15),
    email VARCHAR(100)
);
--------------------------------

----------EXERCÍCIO 03----------
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';
--------------------------------

----------EXERCÍCIO 04----------
CREATE INDEX idx_nome_lower ON clientes (LOWER(nome));
--------------------------------

----------EXERCÍCIO 05 E 06----------
EXPLAIN ANALYZE SELECT * FROM clientes WHERE LOWER(nome) LIKE '%pedro%';
--------------------------------