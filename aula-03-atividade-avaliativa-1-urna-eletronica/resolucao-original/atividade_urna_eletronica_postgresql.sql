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
create or replace function registrar_voto(p_id_eleitor int, p_id_candidato int)
returns text as $$
declare
    ja_votou boolean;
    eleitor_existe boolean;
begin
    -- Verificar se o eleitor existe
    select exists(select 1 from eleitores where id_eleitor = p_id_eleitor) into eleitor_existe;
    
    if not eleitor_existe then
        return 'Erro: Eleitor não cadastrado no sistema.';
    end if;

    -- Verificar se o eleitor já votou
    select votou into ja_votou from eleitores where id_eleitor = p_id_eleitor;

    if ja_votou then
        -- Impedir o registro se já tiver votado 
        return 'Erro: O eleitor já realizou o seu voto e não pode votar novamente.';
    end if;

    -- Registrar o voto na tabela de votos
    insert into votos (id_eleitor, id_candidato)
	values (p_id_eleitor, p_id_candidato);

    -- Atualizar o campo 'votou' do eleitor para TRUE
    update eleitores set votou = TRUE where id_eleitor = p_id_eleitor;

    return 'Voto confirmado com sucesso!';
end;
$$ language plpgsql;
---------Parte 2 – Função para Registrar Voto----------



---------Parte 3 – Funções de Apuração-----------------
-- Retorna a quantidade de votos recebidos por um candidato
create or replace function total_votos_candidato(p_id_candidato int)
returns int as $$
declare
    total int;
begin
    select count (*) into total 
    from votos 
    where id_candidato = p_id_candidato;
    
    return total;
end;
$$ language plpgsql;

-- Retorna o candidato que recebeu mais votos
create or replace function vencedor_eleicao()
returns text as $$
declare
    vencedor text;
begin
    select c.nome into vencedor
    from candidatos c
    inner join votos v on c.id_candidato = v.id_candidato
    group by c.id_candidato, c.nome
    order by count (v.id_voto) desc
    limit 1;

    -- Caso não haja votos ainda
    if vencedor is null then
        return 'Nenhum voto registrado.';
    end if;

    return vencedor;
end;
$$ language plpgsql;

-- Retorna o percentual de votos de um candidato em relação ao total
create or replace function percentual_votos(p_id_candidato int)
returns numeric as $$
declare
    total_geral int;
    votos_candidato int;
begin
    -- Conta o total de votos da eleição
    select count(*) into total_geral from votos;

    -- Evita divisão por zero
    if total_geral = 0 then
        return 0;
    end if;

    -- Conta os votos do candidato específico
     select count(*) into votos_candidato 
    from votos 
    where id_candidato = p_id_candidato;

    -- Calcula o percentual arredondado para 2 casas decimais
    return ROUND((votos_candidato::numeric / total_geral::numeric) * 100, 2);
end;
$$ language plpgsql;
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
-- Criação do usuário mesário
create user mesario with password 'senha_mesario';

-- Permissão para usar o esquema public
grant usage on schema public to mesario;

-- Permissão para executar a função de registro de voto
grant execute on function registrar_voto(int, int) to mesario;

-- Permissão para consultar dados de eleitores e canditados
grant select on eleitores, candidatos to mesario;

-- Garantir que não pode alterar candidatos ou excluir registros
revoke update, delete on candidatos from mesario;
revoke delete on eleitores, votos from mesario;

-- Nota: Como o mesário insere votos via função, ele precisa de acesso à sequência do Serial
grant usage, select on all sequences in schema public to mesario;

---

-- Criação do usuário analista
create user analista with password 'senha_analista';

-- Permissão para usar o esquema public
grant usage on schema public to analista;

-- Permissão para consultar a tabela de votos
grant select on votos to analista;

-- Permissão para executar as funções de apuração
grant execute on function total_votos_candidato(int) to analista;
grant execute on function vencedor_eleicao() to analista;
grant execute on function percentual_votos(int) to analista;

---

-- Criação do usuário administrador
create user administrador with password 'senha_admin';

-- Atribuição de acesso total
grant all privileges on database urna_eletronica to administrador;
grant all privileges on all tables in schema public to administrador;
grant all privileges on all sequences in schema public to administrador;
grant all privileges on all functions in schema public to administrador;
---------Parte 5 – Gerenciamento de Privilégios--------