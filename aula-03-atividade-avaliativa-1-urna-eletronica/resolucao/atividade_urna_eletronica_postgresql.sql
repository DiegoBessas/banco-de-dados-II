-- Atividade avaliativa 1 – Urna eletrônica (PostgreSQL) – versão CORRIGIDA
-- Arquivo feito na aula, com as correções listadas no README da aula (o original está em ../resolucao-original/).
-- Pré-requisito (o arquivo original não tinha): o banco precisa existir. Execute sozinho, conectado ao "postgres":
--     CREATE DATABASE urna_eletronica;
-- e conecte-se a ele para executar o restante. Os usuários são do servidor inteiro; as senhas abaixo são só de demonstração.

---------Parte 1 – Estrutura do Banco de Dados----------
-- Tabela: eleitores
create table eleitores (
    id_eleitor serial primary key,
    nome varchar (100) not null,
    curso varchar (100),
    votou boolean default false
);

-- Tabela: candidatos
create table candidatos (
    id_candidato serial primary key,
    nome varchar(100) not null,
    partido varchar(100),
    curso varchar(100)
);

-- Tabela: votos
create table votos (
    id_voto serial primary key,
    id_eleitor int not null,
    id_candidato int not null,
    data_hora timestamp default current_timestamp,
    foreign key (id_eleitor) references eleitores(id_eleitor),
    foreign key (id_candidato) references candidatos(id_candidato)
);
---------Parte 1 – Estrutura do Banco de Dados----------



---------Parte 2 – Função para Registrar Voto-----------
-- CORREÇÕES: SECURITY DEFINER (o mesário não tem INSERT em votos nem UPDATE em eleitores, então com a
-- função comum ele recebia "permission denied for table votos"); conferência de candidato existente;
-- FOR UPDATE na linha do eleitor (sem ele, dois votos simultâneos do mesmo eleitor passavam os dois).
create or replace function registrar_voto(p_id_eleitor int, p_id_candidato int)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    ja_votou boolean;
begin
    -- 1. Verificar se o eleitor existe e já travar a linha dele até o fim da transação
    select votou into ja_votou
    from eleitores
    where id_eleitor = p_id_eleitor
    for update;

    if not found then
        return 'Erro: Eleitor não cadastrado no sistema.';
    end if;

    -- 2. Verificar se o eleitor já votou: impede o registro
    if coalesce(ja_votou, false) then
        return 'Erro: O eleitor já realizou o seu voto e não pode votar novamente.';
    end if;

    -- (acréscimo) Verificar se o candidato existe, em vez de deixar a chave estrangeira gerar o erro
    if not exists (select 1 from candidatos where id_candidato = p_id_candidato) then
        return 'Erro: Candidato não cadastrado no sistema.';
    end if;

    -- 3. Registrar o voto
    insert into votos (id_eleitor, id_candidato)
    values (p_id_eleitor, p_id_candidato);

    -- 4. Atualizar o campo 'votou' do eleitor
    update eleitores set votou = true where id_eleitor = p_id_eleitor;

    return 'Voto confirmado com sucesso!';
end;
$$;
---------Parte 2 – Função para Registrar Voto----------



---------Parte 3 – Funções de Apuração-----------------
-- CORREÇÃO: vencedor_eleicao com SECURITY DEFINER (o analista só tem SELECT em votos e não enxergava
-- candidatos: "permission denied for table candidatos") e desempate pelo menor id_candidato.
-- Parte 3.1: quantidade de votos recebidos por um candidato
create or replace function total_votos_candidato(p_id_candidato int)
returns int
language plpgsql
as $$
declare
    total int;
begin
    select count(*) into total
    from votos
    where id_candidato = p_id_candidato;

    return total;
end;
$$;

-- Parte 3.2: candidato com mais votos
create or replace function vencedor_eleicao()
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    vencedor text;
begin
    select c.nome into vencedor
    from candidatos c
    inner join votos v on c.id_candidato = v.id_candidato
    group by c.id_candidato, c.nome
    order by count(v.id_voto) desc, c.id_candidato    -- em caso de empate, o menor id
    limit 1;

    -- Caso não haja votos ainda
    if vencedor is null then
        return 'Nenhum voto registrado.';
    end if;

    return vencedor;
end;
$$;

-- Parte 3.3: percentual de votos de um candidato em relação ao total
create or replace function percentual_votos(p_id_candidato int)
returns numeric
language plpgsql
as $$
declare
    total_geral int;
    votos_candidato int;
begin
    select count(*) into total_geral from votos;

    -- Evita divisão por zero
    if total_geral = 0 then
        return 0;
    end if;

    select count(*) into votos_candidato
    from votos
    where id_candidato = p_id_candidato;

    -- Percentual arredondado para 2 casas decimais
    return round((votos_candidato::numeric / total_geral::numeric) * 100, 2);
end;
$$;
---------Parte 3 – Funções de Apuração-----------------



---------Parte 4 – Índices-----------------------------
-- Índice para busca por eleitor na tabela de votos
create index idx_votos_eleitor on votos(id_eleitor);

-- Índice para busca por candidato na tabela de votos
create index idx_votos_candidato on votos(id_candidato);

-- Índice para busca por data e hora do voto
create index idx_votos_data_hora on votos(data_hora);

-- Analisando o desempenho com Explain
explain analyze select count(*) from votos where id_candidato = 1;
---------Parte 4 – Índices-----------------------------



---------Parte 5 – Gerenciamento de Privilégios--------
-- CORREÇÕES: EXECUTE retirado do público (as funções SECURITY DEFINER não podem ficar abertas a todos);
-- o mesário não precisa mais da sequence (a função roda com as permissões do dono);
-- grants de CONNECT/schema para os usuários entrarem no banco.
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
---------Parte 5 – Gerenciamento de Privilégios--------
