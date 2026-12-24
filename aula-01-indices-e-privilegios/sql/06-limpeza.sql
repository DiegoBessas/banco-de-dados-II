-- Aula 01 - Limpeza: apaga os bancos e os usuários de teste desta aula.
-- Conecte-se ao banco "postgres" e execute UM comando por vez no pgAdmin
-- (DROP DATABASE não roda dentro de bloco). Use apenas se quiser refazer tudo do zero.
--
-- Atenção: alguns destes usuários (analista, por exemplo) também são criados pelas aulas 03, 04 e 05.
-- Os usuários são do servidor inteiro; só apague se não houver outro banco dependendo deles.

drop database if exists aula_indices;
drop database if exists aula_clientes_100k;
drop database if exists atividade_bd;
drop database if exists aula_grant;
drop database if exists empresa_db;
drop database if exists bd2_aula2;

drop role if exists usuario_teste;
drop role if exists analista;
drop role if exists editor;
drop role if exists gestor;
drop role if exists dev_user;
drop role if exists admin_user;
drop role if exists read_user;
drop role if exists dante;
