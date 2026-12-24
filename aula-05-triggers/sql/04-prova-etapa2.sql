-- Aula 05 - Prova da 2ª etapa, questões 8 e 9 (cópia de ../resolucao/prova_etapa2.sql com o apagamento inicial)
-- O enunciado da prova não está na pasta da aula; só estas duas questões estão no arquivo.
-- Banco: prova_triggers (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar).
-- Pode ser repetido: o início do script apaga e recria as tabelas.

drop table if exists produtos_auditoria, clientes_auditoria, produtos, clientes cascade;

create table clientes (
	id serial primary key,
	nome varchar(100) not null,
	email varchar(150),
	telefone varchar(20),
	data_cadastro date
);

create table produtos (
	id serial primary key,
	nome varchar(100) not null,
	preco numeric(10,2) not null,
	estoque integer not null,
	data_atualizacao date
);

create table clientes_auditoria (
	id serial primary key,
	cliente_id integer,
	data_operacao timestamp,
	usuario varchar(50)
);

create table produtos_auditoria (
	id serial primary key,
	produto_id integer,
	data_operacao timestamp,
	usuario varchar(50)
);

insert into clientes (nome, email, telefone, data_cadastro)
values 
('ana silva', 'ana.silva@email.com', '31999990001', '2026-05-01'),
('joão pereira', 'joao.pereira@email.com', '31999990002', '2026-05-02'),
('maria souza', 'maria.souza@email.com', '31999990003', '2026-05-03');

insert into produtos (nome, preco, estoque, data_atualizacao)
values
('notebook dell', 3500.00, 10, '2026-05-10'),
('smartphone samsung', 2200.00, 25, '2026-05-11'),
('cadeira gamer', 850.00, 15, '2026-05-12');

insert into clientes_auditoria (cliente_id, data_operacao, usuario)
values
(1, '2026-05-01 10:30:00', 'admin'),
(2, '2026-05-02 11:00:00', 'sistema'),
(3, '2026-05-03 14:15:00', 'admin');

insert into produtos_auditoria (produto_id, data_operacao, usuario)
values
(1, '2026-05-10 09:00:00', 'estoque'),
(2, '2026-05-11 09:30:00', 'admin'),
(3, '2026-05-12 10:00:00', 'estoque');

-- Questão 8
create or replace function registrar_exclusao_cliente()
returns trigger as $$
begin
    insert into clientes_auditoria (cliente_id, data_operacao, usuario)
    values (old.id, current_timestamp, current_user);
    return old;
end;
$$ language plpgsql;

create trigger trg_clientes_delete
after delete on clientes
for each row
execute function registrar_exclusao_cliente();

delete from clientes where nome = 'ana silva';   -- CORREÇÃO: faltava o ponto e vírgula
select * from clientes_auditoria order by id desc;

-- Questão 9
create or replace function registrar_alteracao_produto()
returns trigger as $$
begin
    insert into produtos_auditoria (produto_id, data_operacao, usuario)
    values (old.id, current_timestamp, current_user);
    return new;
end;
$$ language plpgsql;

create trigger trg_produtos_update
after update on produtos
for each row
execute function registrar_alteracao_produto();

update produtos set preco = 900.00 where nome = 'cadeira gamer';   -- CORREÇÃO: faltava o ponto e vírgula
select * from produtos_auditoria order by id desc;