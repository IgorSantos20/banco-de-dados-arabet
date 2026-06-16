create schema arabetDB;


CREATE TABLE arabetdb.usuario (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(255) NOT NULL,
    tipo VARCHAR(20) CHECK (tipo IN ('ADMINISTRADOR', 'APOSTADOR')) NOT NULL
);

CREATE TABLE arabetdb.apostador (
    id_usuario INT PRIMARY KEY REFERENCES arabetdb.usuario(id_usuario) ON DELETE CASCADE,
    data_nascimento DATE NOT NULL,
    saldo DECIMAL(10, 2) DEFAULT 0.00 CHECK (saldo >= 0),
    
    CONSTRAINT chk_idade CHECK (data_nascimento <= CURRENT_DATE - INTERVAL '18 years')
);

CREATE TABLE arabetdb.time_futebol (
    id_time SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    cidade VARCHAR(50) NOT NULL,
    estadio VARCHAR(50)
);

CREATE TABLE arabetdb.partida (
    id_partida SERIAL PRIMARY KEY,
    id_mandante INT REFERENCES arabetdb.time_futebol(id_time) NOT NULL,
    id_visitante INT REFERENCES arabetdb.time_futebol(id_time) NOT NULL,
    data_hora TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'AGENDADA' CHECK (status IN ('AGENDADA', 'EM_ANDAMENTO', 'FINALIZADA')),
    odd_mandante DECIMAL(5, 2) NOT NULL CHECK (odd_mandante > 1),
    odd_empate DECIMAL(5, 2) NOT NULL CHECK (odd_empate > 1),
    odd_visitante DECIMAL(5, 2) NOT NULL CHECK (odd_visitante > 1),
    placar_mandante INT DEFAULT 0 CHECK (placar_mandante >= 0),
    placar_visitante INT DEFAULT 0 CHECK (placar_visitante >= 0),
    CONSTRAINT chk_times_diferentes CHECK (id_mandante <> id_visitante)
);

CREATE TABLE arabetdb.aposta (
    id_aposta SERIAL PRIMARY KEY,
    id_apostador INT REFERENCES arabetdb.apostador(id_usuario) NOT NULL,
    id_partida INT REFERENCES arabetdb.partida(id_partida) NOT NULL,
    valor DECIMAL(10, 2) NOT NULL CHECK (valor > 0),
    palpite VARCHAR(10) CHECK (palpite IN ('MANDANTE', 'EMPATE', 'VISITANTE')) NOT NULL,
    odd_momento DECIMAL(5, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDENTE' CHECK (status IN ('PENDENTE', 'GANHA', 'PERDIDA', 'CANCELADA')),
    data_aposta TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE arabetdb.transacao (
    id_transacao SERIAL PRIMARY KEY,
    id_apostador INT REFERENCES arabetdb.apostador(id_usuario) NOT NULL,
    tipo VARCHAR(10) CHECK (tipo IN ('DEPOSITO', 'SAQUE')) NOT NULL,
    valor DECIMAL(10, 2) NOT NULL CHECK (valor > 0),
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO arabetdb.time_futebol (nome, cidade, estadio) VALUES
('CRB', 'Maceió', 'Rei Pelé'),
('CSA', 'Maceió', 'Rei Pelé'),
('ASA', 'Arapiraca', 'Coaracy da Mata Fonseca'),
('CSE', 'Palmeira dos Índios', 'Juca Sampaio'),
('Murici', 'Murici', 'José Gomes da Costa'),
('Coruripe', 'Coruripe', 'Gerson Amaral');


INSERT INTO arabetdb.usuario (nome, cpf, email, senha, tipo) VALUES
('Admin Sistema', '00000000001', 'admin@alagoasbet.com', 'hash123', 'ADMINISTRADOR'),
('Carlos Silva', '11111111111', 'carlos@email.com', 'hash123', 'APOSTADOR'),
('Maria Oliveira', '22222222222', 'maria@email.com', 'hash123', 'APOSTADOR'),
('João Souza', '33333333333', 'joao@email.com', 'hash123', 'APOSTADOR'),
('Ana Lima', '44444444444', 'ana@email.com', 'hash123', 'APOSTADOR'),
('Pedro Mendes', '55555555555', 'pedro@email.com', 'hash123', 'APOSTADOR');


INSERT INTO arabetdb.apostador (id_usuario, data_nascimento, saldo) VALUES
(2, '1990-05-15', 500.00),
(3, '1985-10-20', 150.50),
(4, '1998-02-10', 1000.00),
(5, '2001-07-30', 50.00),
(6, '1995-12-05', 300.00);


INSERT INTO arabetdb.partida (id_mandante, id_visitante, data_hora, odd_mandante, odd_empate, odd_visitante, status) VALUES
(1, 2, '2026-05-30 16:00:00', 2.10, 3.10, 3.50, 'AGENDADA'), -- CRB x CSA (Clássico)
(3, 4, '2026-05-28 20:00:00', 1.80, 3.20, 4.00, 'AGENDADA'), -- ASA x CSE
(5, 1, '2026-05-25 15:00:00', 5.50, 4.00, 1.40, 'FINALIZADA'), -- Murici x CRB
(2, 6, '2026-05-26 19:00:00', 1.50, 3.80, 5.00, 'FINALIZADA'), -- CSA x Coruripe
(3, 1, '2026-06-05 16:00:00', 3.00, 3.20, 2.20, 'AGENDADA'); -- ASA x CRB


INSERT INTO arabetdb.transacao (id_apostador, tipo, valor) VALUES
(2, 'DEPOSITO', 600.00), (2, 'SAQUE', 100.00),
(3, 'DEPOSITO', 200.00), (3, 'SAQUE', 49.50),
(4, 'DEPOSITO', 1500.00),(4, 'SAQUE', 500.00),
(5, 'DEPOSITO', 50.00),  (6, 'DEPOSITO', 400.00),
(6, 'SAQUE', 100.00),   (2, 'DEPOSITO', 50.00);


INSERT INTO arabetdb.aposta (id_apostador, id_partida, valor, palpite, odd_momento) VALUES
(2, 1, 100.00, 'MANDANTE', 2.10),
(2, 2, 50.00, 'MANDANTE', 1.80),
(3, 1, 20.00, 'EMPATE', 3.10),
(4, 1, 500.00, 'VISITANTE', 3.50),
(4, 3, 200.00, 'VISITANTE', 1.40),
(5, 4, 10.00, 'MANDANTE', 1.50),
(6, 2, 100.00, 'VISITANTE', 4.00),
(6, 5, 50.00, 'EMPATE', 3.20),
(2, 5, 80.00, 'MANDANTE', 3.00),
(3, 4, 30.00, 'EMPATE', 3.80);

SELECT id_partida, data_hora, odd_mandante, odd_visitante 
FROM arabetdb.partida 
WHERE status = 'AGENDADA' 
ORDER BY data_hora ASC;

SELECT u.nome, a.valor, a.palpite, a.odd_momento 
FROM arabetdb.aposta a
INNER JOIN arabetdb.usuario u ON a.id_apostador = u.id_usuario;


SELECT u.nome, ap.saldo
FROM arabetdb.apostador ap
INNER JOIN arabetdb.usuario u ON ap.id_usuario = u.id_usuario
WHERE ap.saldo > (
    SELECT AVG(valor) 
    FROM arabetdb.aposta a 
    WHERE a.id_apostador = ap.id_usuario
);


SELECT u.nome, SUM(a.valor) as total_apostado
FROM arabetdb.aposta a
INNER JOIN arabetdb.usuario u ON a.id_apostador = u.id_usuario
GROUP BY u.nome
HAVING SUM(a.valor) > 200.00;


CREATE VIEW vw_painel_jogos AS
SELECT 
    p.id_partida,
    tm.nome AS mandante,
    tv.nome AS visitante,
    p.data_hora,
    p.odd_mandante,
    p.odd_empate,
    p.odd_visitante,
    p.status
FROM arabetdb.partida p
INNER JOIN arabetdb.time_futebol tm ON p.id_mandante = tm.id_time
INNER JOIN arabetdb.time_futebol tv ON p.id_visitante = tv.id_time;

SELECT * FROM vw_painel_jogos;

create index idx_partida_status_data on arabetdb.partida(status, data_hora);
create index idx_aposta_id_apostador on arabetdb.aposta(id_apostador);
create index idx_usuario_nome on arabetdb.usuario(nome);

create role gestor_sistema;
create role analista_riscos;
create role operador_jogos;

grant all privileges on all tables in schema arabetdb to gestor_sistema;
grant select on arabetdb.aposta, arabetdb.transacao, arabetdb.apostador to analista_riscos;
grant select, insert, update on arabetdb.partida, arabetdb.time_futebol to operador_jogos;

create view arabetdb.vw_apostador_publico as
select id_usuario, nome, email from arabetdb.usuario where tipo = 'APOSTADOR';

revoke all on arabetdb.usuario from operador_jogos;
grant select on arabetdb.vw_apostador_publico to operador_jogos;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO arabetdb.usuario (nome, cpf, email, senha, tipo) VALUES
('Admin Garibaldo', '458746254', 'garibaldo@arabet.com', crypt('admin123', gen_salt('bf')), 'ADMINISTRADOR'),
('Mestre Yoda', '458455236', 'yoda@email.com', crypt('senha123', gen_salt('bf')), 'APOSTADOR'),
('Anakin Skywalker', '458452698', 'anakin@email.com', crypt('senha123', gen_salt('bf')), 'APOSTADOR'),
('Peter Parker', '254874125', 'peter@email.com', crypt('senha123', gen_salt('bf')), 'APOSTADOR'),
('Tony Stark', '546325415', 'tony@email.com', crypt('senha123', gen_salt('bf')), 'APOSTADOR'),
('Wagner Moura', '125478962', 'wagner@email.com', crypt('senha123', gen_salt('bf')), 'APOSTADOR');

SELECT * FROM arabetdb.vw_apostador_publico;

SELECT nome, senha FROM arabetdb.usuario;