-- Aula 03 - Urna eletrônica - Partes 2 e 3: função de voto e funções de apuração
-- Banco: urna_eletronica   (execute depois do 01-tabelas.sql)
--
-- CORREÇÕES em relação ao arquivo feito na aula (detalhes no README da aula):
--   * registrar_voto e vencedor_eleicao agora são SECURITY DEFINER (rodam com as permissões do dono);
--     sem isso, o mesário e o analista, que não têm permissão direta nas tabelas, recebiam
--     "permission denied" ao chamar as funções;
--   * por serem SECURITY DEFINER, fixam o search_path e o EXECUTE é retirado do público (ver 04);
--   * registrar_voto confere se o candidato existe e trava a linha do eleitor (FOR UPDATE), para
--     impedir voto duplo em duas conexões simultâneas;
--   * vencedor_eleicao tem desempate determinístico (menor id_candidato).

-- Parte 2: registrar_voto(id_eleitor, id_candidato)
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
