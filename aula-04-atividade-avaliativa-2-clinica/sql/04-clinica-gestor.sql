-- Aula 04 - Clínica - Usuário do gestor, com permissão de leitura  (ACRESCENTADO NESTE REPOSITÓRIO)
-- Banco: clinica_bd2   (execute depois do 03-clinica-funcoes.sql)
--
-- O enunciado pede "criar um usuário para o gestor da empresa, onde ele poderá ter permissão de leitura
-- dos dados", mas o arquivo entregue pelo grupo não tem esse comando. Este script mostra uma forma de
-- fazê-lo; NÃO faz parte do que o grupo entregou.
--
-- Usuários são do servidor inteiro; a senha abaixo é apenas de demonstração, para laboratório local.
-- O script pode ser repetido.

do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'gestor_clinica') then
        create user gestor_clinica with password 'senha_demo_gestor_clinica';
    end if;
end $$;

grant connect on database clinica_bd2 to gestor_clinica;
grant usage on schema public to gestor_clinica;

-- Leitura em todas as tabelas (e nada além disso)
grant select on paciente, medico, tipo_exame, atendimento, exame to gestor_clinica;

-- As funções são SECURITY INVOKER (rodam com as permissões de quem chama): por isso o gestor precisa do
-- SELECT acima para elas funcionarem. O EXECUTE já vem aberto a todos, mas é concedido de forma explícita.
grant execute on function clientes_por_cidade(), valor_total_por_exame(), valor_total_por_cidade(),
                          resultado_por_atendimento(int) to gestor_clinica;
