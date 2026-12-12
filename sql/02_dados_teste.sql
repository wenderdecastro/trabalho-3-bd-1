-- ============================================================================
-- ACH 2004 - Banco de Dados 1 | EACH - USP
-- Carga de Dados de Teste (Parte 3)
--
-- Toda a carga de participantes, jogos, joga e movimentos ocorre dentro de
-- uma única transação (BEGIN ... COMMIT) para respeitar os CONSTRAINT TRIGGERS
-- DEFERRABLE INITIALLY DEFERRED (Restrições 1, 3 e 5).
-- ============================================================================

BEGIN;

-- 1. PAÍSES (numerados consecutivamente em ordem alfabética)
-- Inclui Japão (6) sem participantes para refletir o enunciado.
INSERT INTO Pais (NumPais, NomePais, NumClubes) VALUES
    (1, 'Alemanha',  45),
    (2, 'Argentina', 30),
    (3, 'Brasil',    60),
    (4, 'Espanha',   52),
    (5, 'França',    48),
    (6, 'Japão',     18);

-- 2. HOTÉIS
INSERT INTO Hotel (NomeHotel, EndHotel, Telefone) VALUES
    ('Hotel Grand Paulista',   'Av. Paulista, 1500 - São Paulo/SP',       '(11) 3100-1000'),
    ('Hotel Ibirapuera Palace','Av. Ibirapuera, 2200 - São Paulo/SP',     '(11) 3200-2000'),
    ('Hotel Jardins Suites',   'Rua Oscar Freire, 850 - São Paulo/SP',    '(11) 3300-3000');

-- 3. SALÕES
INSERT INTO Salao (IdSal, NomeHotel, Capacidade) VALUES
    (101, 'Hotel Grand Paulista',    200),
    (102, 'Hotel Grand Paulista',    120),
    (201, 'Hotel Ibirapuera Palace', 150),
    (301, 'Hotel Jardins Suites',     80);

-- 4. MEIOS DE RETRANSMISSÃO DOS SALÕES (MEDIOSAL)
INSERT INTO MedioSal (IdSal, Medio) VALUES
    (101, 'Televisão'),
    (101, 'Streaming'),
    (101, 'Rádio'),
    (102, 'Vídeo'),
    (102, 'Rádio'),
    (201, 'Televisão'),
    (201, 'Vídeo'),
    (301, 'Rádio');

-- 5. PARTICIPANTES (6 Jogadores + 3 Árbitros)
INSERT INTO Participante (NumAssoc, NomeAssoc, Endereco, TelContato, CodPais, TipoPart) VALUES
    (101, 'Carlos Silva',     'Rua Augusta, 400 - São Paulo',        '+55 11 98111-1111', 3, 'J'),
    (102, 'Ana Souza',        'Av. Atlântica, 900 - Rio de Janeiro', '+55 21 98222-2222', 3, 'J'),
    (103, 'Mateo Gómez',      'Av. Corrientes, 1200 - Buenos Aires', '+54 11 4333-3333',  2, 'J'),
    (104, 'Lukas Weber',      'Friedrichstrasse, 88 - Berlim',       '+49 30 5444-4444',  1, 'J'),
    (105, 'Sofía Morales',    'Calle Gran Vía, 45 - Madri',          '+34 91 555-5555',   4, 'J'),
    (106, 'Camille Laurent',  'Rue de Rivoli, 72 - Paris',           '+33 1 4666-6666',   5, 'J'),
    (201, 'Diego Fernández',  'Av. Santa Fe, 2100 - Buenos Aires',   '+54 11 4777-7777',  2, 'A'),
    (202, 'Hannah Fischer',   'Maximilianstrasse, 19 - Munique',     '+49 89 5888-8888',  1, 'A'),
    (203, 'Roberto Almeida',  'Rua Vergueiro, 1100 - São Paulo',     '+55 11 98999-9999', 3, 'A');

-- 6. JOGADORES (nível de 1 a 10)
INSERT INTO Jogador (NumAssoc, Nivel) VALUES
    (101, 9),
    (102, 8),
    (103, 9),
    (104, 10),
    (105, 7),
    (106, 8);

-- 7. HISTÓRICO DE CAMPEONATOS (CAMPPART)
-- Participantes que já foram Jogador E Árbitro analisando todos os campeonatos:
--   * 201 (Diego Fernández): Jogador no Mundial 2022 + Árbitro no Mundial 2024 e atual
--   * 203 (Roberto Almeida): Jogador no Pan-Americano 2023 + Árbitro no atual
--   * 104 (Lukas Weber):     Árbitro no Europeu 2021 + Jogador no Mundial 2024 e atual
INSERT INTO CampPart (NumAssoc, NomeCamp, TipoParticip) VALUES
    (101, 'Mundial 2024',         'Jogador'),
    (102, 'Sul-Americano 2023',   'Jogador'),
    (103, 'Sul-Americano 2023',   'Jogador'),
    (104, 'Europeu 2021',         'Arbitro'),
    (104, 'Mundial 2024',         'Jogador'),
    (105, 'Ibero-Americano 2024', 'Jogador'),
    (106, 'Europeu 2023',         'Jogador'),
    (201, 'Mundial 2022',         'Jogador'),
    (201, 'Mundial 2024',         'Arbitro'),
    (202, 'Europeu 2022',         'Arbitro'),
    (202, 'Mundial 2024',         'Arbitro'),
    (203, 'Pan-Americano 2023',   'Jogador');

-- 8. ACOMODAÇÕES (ACOMODA)
-- Projetadas para testar a Consulta 3:
--   * 101 (Carlos Silva):    jogou Grand Paulista (10/11) e Ibirapuera Palace (11/11) -> ACOMODADO EM AMBOS NAS DATAS!
--   * 102 (Ana Souza):       jogou Grand Paulista (10/11) e Jardins Suites (13/11)    -> ACOMODADA EM AMBOS NAS DATAS!
--   * 106 (Camille Laurent): jogou Ibirapuera Palace (11/11) e Grand Paulista (12/11) -> ACOMODADA EM AMBOS NAS DATAS!
--   * 103 (Mateo Gómez):     ficou só no Grand Paulista, mas jogou no Ibirapuera (12/11) -> NÃO entra na C3
--   * 104 (Lukas Weber):     hospedou-se no Ibirapuera só a partir de 13/11, mas jogou lá em 12/11 -> NÃO entra na C3
--   * 105 (Sofía Morales):   ficou no Jardins Suites, mas jogou no Grand Paulista -> NÃO entra na C3
INSERT INTO Acomoda (NomeHotel, NumAssoc, DataEntrada, DataSaida) VALUES
    ('Hotel Grand Paulista',    101, '2026-11-09', '2026-11-10'),
    ('Hotel Ibirapuera Palace', 101, '2026-11-11', '2026-11-12'),
    ('Hotel Grand Paulista',    102, '2026-11-09', '2026-11-11'),
    ('Hotel Jardins Suites',    102, '2026-11-12', '2026-11-14'),
    ('Hotel Grand Paulista',    103, '2026-11-09', '2026-11-13'),
    ('Hotel Grand Paulista',    104, '2026-11-09', '2026-11-11'),
    ('Hotel Ibirapuera Palace', 104, '2026-11-13', '2026-11-15'),
    ('Hotel Jardins Suites',    105, '2026-11-10', '2026-11-14'),
    ('Hotel Ibirapuera Palace', 106, '2026-11-10', '2026-11-11'),
    ('Hotel Grand Paulista',    106, '2026-11-12', '2026-11-13'),
    ('Hotel Grand Paulista',    201, '2026-11-09', '2026-11-14'),
    ('Hotel Ibirapuera Palace', 202, '2026-11-09', '2026-11-13'),
    ('Hotel Grand Paulista',    203, '2026-11-10', '2026-11-13');

-- 9. JOGOS (7 jogos: 4 no Grand Paulista, 2 no Ibirapuera Palace, 1 no Jardins Suites)
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES
    (1, 201, 101, 180, 10, 11, 2026),
    (2, 202, 102, 110, 10, 11, 2026),
    (3, 203, 101, 195, 11, 11, 2026),
    (4, 201, 101, 150, 12, 11, 2026),
    (5, 202, 201, 140, 11, 11, 2026),
    (6, 203, 201, 130, 12, 11, 2026),
    (7, 201, 301,  75, 13, 11, 2026);

-- 10. JOGA (exatamente 2 jogadores por jogo, Brancas e Pretas, país != país do árbitro)
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES
    -- Jogo 1 (Arb: 201 Arg | Grand Paulista, 10/11): Carlos (Bra) vs Lukas (Ale)
    (1, 101, 'Brancas'),
    (1, 104, 'Pretas'),
    -- Jogo 2 (Arb: 202 Ale | Grand Paulista, 10/11): Ana (Bra) vs Mateo (Arg)
    (2, 102, 'Brancas'),
    (2, 103, 'Pretas'),
    -- Jogo 3 (Arb: 203 Bra | Grand Paulista, 11/11): Mateo (Arg) vs Sofía (Esp)
    (3, 103, 'Brancas'),
    (3, 105, 'Pretas'),
    -- Jogo 4 (Arb: 201 Arg | Grand Paulista, 12/11): Sofía (Esp) vs Camille (Fra)
    (4, 105, 'Brancas'),
    (4, 106, 'Pretas'),
    -- Jogo 5 (Arb: 202 Ale | Ibirapuera Palace, 11/11): Carlos (Bra) vs Camille (Fra)
    (5, 101, 'Brancas'),
    (5, 106, 'Pretas'),
    -- Jogo 6 (Arb: 203 Bra | Ibirapuera Palace, 12/11): Lukas (Ale) vs Mateo (Arg)
    (6, 104, 'Brancas'),
    (6, 103, 'Pretas'),
    -- Jogo 7 (Arb: 201 Arg | Jardins Suites, 13/11): Ana (Bra) vs Sofía (Esp)
    (7, 102, 'Brancas'),
    (7, 105, 'Pretas');

-- 11. MOVIMENTOS (pelo menos 2 movimentos por jogo)
INSERT INTO Movimento (CodJogo, IdMov, Jogada, Comentario) VALUES
    (1, 1, '1. e4',   'Abertura clássica do peão do rei.'),
    (1, 2, '1... c5', 'Defesa Siciliana escolhida pelas pretas.'),
    (1, 3, '2. Nf3',  'Desenvolvimento natural do cavalo.'),

    (2, 1, '1. d4',   'Abertura do peão da dama.'),
    (2, 2, '1... Nf6','Resposta flexível das pretas.'),

    (3, 1, '1. c4',   'Abertura Inglesa visando controle de d5.'),
    (3, 2, '1... e5', 'Siciliana invertida.'),

    (4, 1, '1. e4',   'Início agressivo no centro.'),
    (4, 2, '1... e6', 'Defesa Francesa sólida.'),

    (5, 1, '1. Nf3',  'Abertura Réti.'),
    (5, 2, '1... d5', 'Ocupação imediata do centro.'),

    (6, 1, '1. d4',   'Controle central clássico.'),
    (6, 2, '1... d5', 'Simetria no centro.'),

    (7, 1, '1. e4',   'Peão do rei.'),
    (7, 2, '1... e5', 'Jogo aberto.');

COMMIT;
