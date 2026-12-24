---------EXERCÍCIO 01----------
-- CORREÇÃO: o arquivo original começava no exercício 02 e faltava este comando
-- (por isso os GRANT ... ON DATABASE empresa_db falhavam). Execute-o sozinho, conectado ao
-- banco "postgres"; em seguida conecte-se ao empresa_db para executar o restante.
CREATE DATABASE empresa_db;
-------------------------------

---------EXERCÍCIO 02----------
CREATE USER admin_user WITH PASSWORD 'senha_admin_123';

CREATE USER dev_user WITH PASSWORD 'senha_dev_123';

CREATE USER read_user WITH PASSWORD 'senha_read_123';
-------------------------------

---------EXERCÍCIO 03----------
CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT UNIQUE,
    phone TEXT
);
-------------------------------

---------EXERCÍCIO 04----------
GRANT ALL PRIVILEGES ON DATABASE empresa_db TO admin_user;
GRANT ALL PRIVILEGES ON SCHEMA public TO admin_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_user;

GRANT CONNECT ON DATABASE empresa_db TO dev_user;
GRANT USAGE, CREATE ON SCHEMA public TO dev_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE clientes TO dev_user;
GRANT USAGE, SELECT ON SEQUENCE clientes_id_seq TO dev_user;

GRANT CONNECT ON DATABASE empresa_db TO read_user;
GRANT USAGE ON SCHEMA public TO read_user;
GRANT SELECT ON TABLE clientes TO read_user;
---------------------------------