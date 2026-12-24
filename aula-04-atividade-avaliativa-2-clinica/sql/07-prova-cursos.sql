-- Aula 04 - Prova da 1ª etapa: instrutores, cursos e matrículas (funções, índice e usuário com permissão de leitura)
-- Banco: prova_cursos   (crie com 00-criar-bancos.sql e conecte-se a ele antes de executar)
-- Este script apaga e recria as tabelas, então pode ser repetido. O enunciado da prova não está na pasta da aula;
-- o arquivo é a resolução feita pelo Diego (cópia de resolucao/prova1.sql).

-- CRIAÇÃO DAS TABELAS

drop table if exists matriculas, cursos, instrutores cascade;

create table instrutores (
	id serial primary key,
	nome varchar (100),
	area varchar (50)
);

create table cursos (
	id serial primary key,
	nome varchar (100),
	preco numeric (14,2),
	vagas integer,
	instrutor_id integer references instrutores (id)
);

create table matriculas (
	id serial primary key,
	curso_id integer references cursos (id),
	aluno varchar (100),
	data_matricula date
);

-- CRIAÇÃO DOS INSERTS

insert into instrutores (nome, area) values
('Carlos Silva', 'Programação'),
('Mariana Souza', 'Design'),
('João Pereira', 'Marketing'),
('Ana Costa', 'Finanças');


insert into cursos (nome, preco, vagas, instrutor_id) values
('Curso de Python Básico', 499.90, 30, 1),
('Design Gráfico com Photoshop', 699.00, 25, 2),
('Marketing Digital Avançado', 899.50, 20, 3),
('Gestão Financeira Empresarial', 1200.00, 15, 4);


insert into matriculas (curso_id, aluno, data_matricula) values
(1, 'Pedro Almeida', '2026-03-01'),
(1, 'Fernanda Lima', '2026-03-02'),
(2, 'Ricardo Santos', '2026-03-05'),
(3, 'Juliana Martins', '2026-03-10'),
(4, 'Lucas Oliveira', '2026-03-12');

-- EXERCÍCIO 01

create or replace function total_arrecadado_curso (id_curso integer)
returns numeric as $$
declare
	quantidade_mat integer;
	preco_curso numeric (14,2);
	total numeric (14,2);
begin
	select count (curso_id) into quantidade_mat from matriculas
	where curso_id = id_curso;
	select preco into preco_curso from cursos
	where id = id_curso;
	total := preco_curso * quantidade_mat;
	return total;
end;
$$ language plpgsql;

select total_arrecadado_curso (4);

-- EXERCÍCIO 02

create or replace function verificar_vagas (id_curso integer)
returns text as $$
declare
	quantidade_mat integer;
	quantidade_vag integer;
	total integer;
begin
	select count (curso_id) into quantidade_mat from matriculas
	where curso_id = id_curso;
	select vagas into quantidade_vag from cursos
	where id = id_curso;
	total := quantidade_vag - quantidade_mat;
	if total > 0 then
		return 'Vagas Disponíveis';
	else
		return 'Vagas Esgotadas';
	end if;
end;
$$ language plpgsql;

select verificar_vagas (1);

-- EXERCÍCIO 03

create or replace function cursos_acima_preco (valor numeric)
returns table (id_curso integer, nome varchar, preco numeric) as $$
begin
	return query
	select c.id, c.nome, c.preco
	from cursos c
	where c.preco >= valor;
end;
$$ language plpgsql;

select * from cursos_acima_preco(700);   -- AJUSTE de apresentação: sem o "* from" a função devolve cada linha como um único valor composto

-- EXERCÍCIO 04

create index idx_mat_curso on matriculas (curso_id);

select * from matriculas where curso_id = 1;

explain analyze select * FROM matriculas where curso_id = 1;

-- EXERCÍCIO 05

-- AJUSTE: senha de demonstração (só para laboratório) no lugar de uma senha de 3 dígitos, e o usuário só é criado se ainda não existir
do $$
begin
	if not exists (select 1 from pg_roles where rolname = 'analista_curso') then
		create user analista_curso with password 'senha_demo_analista_curso';
	end if;
end $$;

grant select on cursos to analista_curso;

grant select on matriculas to analista_curso;
