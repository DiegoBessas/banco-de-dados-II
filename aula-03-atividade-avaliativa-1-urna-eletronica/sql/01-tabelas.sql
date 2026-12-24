-- Aula 03 - Urna eletrônica - Parte 1: estrutura do banco de dados
-- Banco: urna_eletronica   (crie com 00-criar-banco.sql e conecte-se a ele antes de executar)
-- Os scripts 01 a 05 devem ser executados em ordem. Este script apaga e recria as tabelas, então
-- pode ser repetido (os votos e cadastros anteriores são perdidos).

drop table if exists votos, candidatos, eleitores cascade;

-- Tabela: eleitores
create table eleitores (
    id_eleitor serial primary key,
    nome varchar(100) not null,
    curso varchar(100),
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
-- Observação de projeto: o enunciado liga cada voto ao eleitor (id_eleitor), então quem puder ler a
-- tabela votos consegue ver em quem cada pessoa votou: o voto NÃO é secreto. Para uma eleição de
-- verdade, o registro de quem votou (eleitores.votou) ficaria separado do conteúdo do voto.
