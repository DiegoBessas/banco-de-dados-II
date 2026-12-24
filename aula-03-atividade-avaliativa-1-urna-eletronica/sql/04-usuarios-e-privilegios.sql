-- Aula 03 - Urna eletrônica - Parte 5: usuários e privilégios
-- Banco: urna_eletronica   (execute depois do 03-indices.sql)
--
-- Usuários são do servidor inteiro (valem para todos os bancos); por isso são criados só se ainda não
-- existirem. As senhas são APENAS de demonstração, para laboratório local.
-- O script pode ser repetido.

do $$
declare u text;
begin
    foreach u in array array['mesario', 'analista', 'administrador'] loop
        if not exists (select 1 from pg_roles where rolname = u) then
            execute format('create user %I with password %L', u, 'senha_demo_' || u);
        end if;
    end loop;
end $$;

-- Por padrão o PostgreSQL dá EXECUTE a TODOS (PUBLIC) em toda função nova. Como registrar_voto e
-- vencedor_eleicao são SECURITY DEFINER (rodam com as permissões do dono), isso precisa ser retirado:
-- senão qualquer usuário poderia registrar votos.
revoke execute on function registrar_voto(int, int) from public;
revoke execute on function vencedor_eleicao() from public;
revoke execute on function total_votos_candidato(int) from public;
revoke execute on function percentual_votos(int) from public;

-- ---------------------------------------------------------------
-- mesario: registra votos e consulta dados básicos; não altera candidatos nem exclui registros
-- ---------------------------------------------------------------
grant connect on database urna_eletronica to mesario;
grant usage on schema public to mesario;
grant execute on function registrar_voto(int, int) to mesario;
grant select on eleitores, candidatos to mesario;

-- O mesário não tem INSERT em votos nem UPDATE em eleitores: o voto só entra pela função. Não é
-- preciso conceder a sequence do serial, porque a função roda com as permissões do dono.
-- (os dois revoke abaixo já não têm efeito, porque nada foi concedido; ficam como documentação)
revoke insert, update, delete on candidatos from mesario;
revoke insert, update, delete on eleitores, votos from mesario;

-- ---------------------------------------------------------------
-- analista: consulta os resultados e executa as funções de apuração
-- ---------------------------------------------------------------
grant connect on database urna_eletronica to analista;
grant usage on schema public to analista;
grant select on votos to analista;
grant execute on function total_votos_candidato(int) to analista;
grant execute on function vencedor_eleicao() to analista;
grant execute on function percentual_votos(int) to analista;

-- ---------------------------------------------------------------
-- administrador: acesso total
-- ---------------------------------------------------------------
grant all privileges on database urna_eletronica to administrador;
grant all privileges on schema public to administrador;
grant all privileges on all tables in schema public to administrador;
grant all privileges on all sequences in schema public to administrador;
grant all privileges on all functions in schema public to administrador;
