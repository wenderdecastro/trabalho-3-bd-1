-- ============================================================================
-- ACH 2004 - Banco de Dados 1 | EACH - USP
-- Trabalho Semestral - Campeonato de Xadrez (Parte 3)
-- SGBD: PostgreSQL 16
--
-- Integrantes:
--   16983511 - Andrew Luigi Ferreira Lima
--   16834622 - Wender de Castro
--   17014682 - Vinicios Conceição de São José
--
-- Criação das 11 relações, chaves, constraints e triggers das 7 restrições.
-- ============================================================================

-- Limpeza segura para permitir reexecução do script
DROP TABLE IF EXISTS Movimento CASCADE;
DROP TABLE IF EXISTS Joga CASCADE;
DROP TABLE IF EXISTS Jogo CASCADE;
DROP TABLE IF EXISTS Acomoda CASCADE;
DROP TABLE IF EXISTS CampPart CASCADE;
DROP TABLE IF EXISTS Jogador CASCADE;
DROP TABLE IF EXISTS Participante CASCADE;
DROP TABLE IF EXISTS MedioSal CASCADE;
DROP TABLE IF EXISTS Salao CASCADE;
DROP TABLE IF EXISTS Hotel CASCADE;
DROP TABLE IF EXISTS Pais CASCADE;

-- ============================================================================
-- 1. CRIAÇÃO DAS TABELAS (LDD)
-- ============================================================================

-- 1.1 PAIS
CREATE TABLE Pais (
    NumPais     INTEGER         NOT NULL,
    NomePais    VARCHAR(60)     NOT NULL,
    NumClubes   INTEGER         NOT NULL DEFAULT 0,
    CONSTRAINT pk_pais PRIMARY KEY (NumPais),
    CONSTRAINT uq_pais_nome UNIQUE (NomePais),
    CONSTRAINT ck_pais_numclubes CHECK (NumClubes >= 0)
);

-- 1.2 HOTEL
CREATE TABLE Hotel (
    NomeHotel   VARCHAR(100)    NOT NULL,
    EndHotel    VARCHAR(200)    NOT NULL,
    Telefone    VARCHAR(20)     NOT NULL,
    CONSTRAINT pk_hotel PRIMARY KEY (NomeHotel)
);

-- 1.3 SALAO
CREATE TABLE Salao (
    IdSal       INTEGER         NOT NULL,
    NomeHotel   VARCHAR(100)    NOT NULL,
    Capacidade  INTEGER         NOT NULL,
    CONSTRAINT pk_salao PRIMARY KEY (IdSal),
    CONSTRAINT fk_salao_hotel FOREIGN KEY (NomeHotel)
        REFERENCES Hotel(NomeHotel)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_salao_capacidade CHECK (Capacidade > 0)
);

-- 1.4 MEDIOSAL (atributo multivalorado Medios de Salao)
CREATE TABLE MedioSal (
    IdSal       INTEGER         NOT NULL,
    Medio       VARCHAR(50)     NOT NULL,
    CONSTRAINT pk_mediosal PRIMARY KEY (IdSal, Medio),
    CONSTRAINT fk_mediosal_salao FOREIGN KEY (IdSal)
        REFERENCES Salao(IdSal)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 1.5 PARTICIPANTE (superclasse; TipoPart distingue 'J' = Jogador, 'A' = Arbitro)
CREATE TABLE Participante (
    NumAssoc    INTEGER         NOT NULL,
    NomeAssoc   VARCHAR(100)    NOT NULL,
    Endereco    VARCHAR(200)    NOT NULL,
    TelContato  VARCHAR(20)     NOT NULL,
    CodPais     INTEGER         NOT NULL,
    TipoPart    CHAR(1)         NOT NULL,
    CONSTRAINT pk_participante PRIMARY KEY (NumAssoc),
    CONSTRAINT fk_participante_pais FOREIGN KEY (CodPais)
        REFERENCES Pais(NumPais)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_participante_tipo CHECK (TipoPart IN ('J', 'A'))
);

-- 1.6 JOGADOR (subclasse com atributo específico Nivel; Arbitro não possui atributos próprios)
CREATE TABLE Jogador (
    NumAssoc    INTEGER         NOT NULL,
    Nivel       INTEGER         NOT NULL,
    CONSTRAINT pk_jogador PRIMARY KEY (NumAssoc),
    CONSTRAINT fk_jogador_participante FOREIGN KEY (NumAssoc)
        REFERENCES Participante(NumAssoc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_jogador_nivel CHECK (Nivel BETWEEN 1 AND 10)
);

-- 1.7 CAMPPART (atributo multivalorado composto Campeonato de Participante)
-- PK inclui TipoParticip para permitir registrar alguém que foi jogador e árbitro
-- em campeonatos distintos ou até no mesmo campeonato.
CREATE TABLE CampPart (
    NumAssoc     INTEGER        NOT NULL,
    NomeCamp     VARCHAR(100)   NOT NULL,
    TipoParticip VARCHAR(20)    NOT NULL,
    CONSTRAINT pk_camppart PRIMARY KEY (NumAssoc, NomeCamp, TipoParticip),
    CONSTRAINT fk_camppart_participante FOREIGN KEY (NumAssoc)
        REFERENCES Participante(NumAssoc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_camppart_tipo CHECK (TipoParticip IN ('Jogador', 'Arbitro'))
);

-- 1.8 ACOMODA (relacionamento N:M entre Hotel e Participante)
-- DataEntrada incluída na PK para permitir múltiplas estadias no mesmo hotel em datas diferentes.
CREATE TABLE Acomoda (
    NomeHotel   VARCHAR(100)    NOT NULL,
    NumAssoc    INTEGER         NOT NULL,
    DataEntrada DATE            NOT NULL,
    DataSaida   DATE            NOT NULL,
    CONSTRAINT pk_acomoda PRIMARY KEY (NomeHotel, NumAssoc, DataEntrada),
    CONSTRAINT fk_acomoda_hotel FOREIGN KEY (NomeHotel)
        REFERENCES Hotel(NomeHotel)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_acomoda_participante FOREIGN KEY (NumAssoc)
        REFERENCES Participante(NumAssoc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_acomoda_datas CHECK (DataSaida >= DataEntrada)
);

-- 1.9 JOGO
-- Restrição 7 (um jogo por dia em cada salão) garantida por UQ_JOGO_SALAO_DIA.
CREATE TABLE Jogo (
    CodJogo     INTEGER         NOT NULL,
    NumArb      INTEGER         NOT NULL,
    IdSal       INTEGER         NOT NULL,
    EntrVend    INTEGER         NOT NULL DEFAULT 0,
    DiaJorn     INTEGER         NOT NULL,
    MesJorn     INTEGER         NOT NULL,
    AnoJorn     INTEGER         NOT NULL,
    CONSTRAINT pk_jogo PRIMARY KEY (CodJogo),
    CONSTRAINT fk_jogo_arbitro FOREIGN KEY (NumArb)
        REFERENCES Participante(NumAssoc)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_jogo_salao FOREIGN KEY (IdSal)
        REFERENCES Salao(IdSal)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_jogo_entrvend CHECK (EntrVend >= 0),
    CONSTRAINT ck_jogo_dia CHECK (DiaJorn BETWEEN 1 AND 31),
    CONSTRAINT ck_jogo_mes CHECK (MesJorn BETWEEN 1 AND 12),
    CONSTRAINT ck_jogo_ano CHECK (AnoJorn >= 2000),
    -- RESTRIÇÃO 7: Em uma sala (salão), no máximo um jogo por dia
    CONSTRAINT uq_jogo_salao_dia UNIQUE (IdSal, DiaJorn, MesJorn, AnoJorn)
);

-- 1.10 JOGA (relacionamento N:M entre Jogador e Jogo)
-- Restrição 6 (jogador não joga contra si mesmo) garantida por PK (CodJogo, NumJogador).
-- Limite superior de 2 jogadores por jogo garantido por UQ_JOGA_COR + CK_JOGA_COR.
CREATE TABLE Joga (
    CodJogo     INTEGER         NOT NULL,
    NumJogador  INTEGER         NOT NULL,
    Cor         VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_joga PRIMARY KEY (CodJogo, NumJogador),
    CONSTRAINT fk_joga_jogo FOREIGN KEY (CodJogo)
        REFERENCES Jogo(CodJogo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_joga_jogador FOREIGN KEY (NumJogador)
        REFERENCES Jogador(NumAssoc)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_joga_cor CHECK (Cor IN ('Brancas', 'Pretas')),
    CONSTRAINT uq_joga_cor UNIQUE (CodJogo, Cor)
);

-- 1.11 MOVIMENTO (entidade fraca identificada por Jogo)
CREATE TABLE Movimento (
    CodJogo     INTEGER         NOT NULL,
    IdMov       INTEGER         NOT NULL,
    Jogada      VARCHAR(20)     NOT NULL,
    Comentario  TEXT,
    CONSTRAINT pk_movimento PRIMARY KEY (CodJogo, IdMov),
    CONSTRAINT fk_movimento_jogo FOREIGN KEY (CodJogo)
        REFERENCES Jogo(CodJogo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_movimento_id CHECK (IdMov > 0)
);

-- ============================================================================
-- 2. TRIGGERS AUXILIARES DE ESPECIALIZAÇÃO DISJUNTA (JOGADOR vs ARBITRO)
-- Como o esquema oficial não cria tabela Arbitro separada, estes triggers
-- garantem que apenas TipoPart = 'J' entre em Jogador e apenas TipoPart = 'A'
-- arbitre jogos em Jogo.NumArb.
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_validar_jogador_tipo()
RETURNS TRIGGER AS $$
DECLARE
    v_tipo CHAR(1);
BEGIN
    SELECT TipoPart INTO v_tipo
    FROM Participante
    WHERE NumAssoc = NEW.NumAssoc;

    IF v_tipo IS DISTINCT FROM 'J' THEN
        RAISE EXCEPTION 'Participante % não é do tipo Jogador (TipoPart = ''%'') e não pode ser inserido em Jogador.',
            NEW.NumAssoc, v_tipo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_jogador_validar_tipo
BEFORE INSERT OR UPDATE ON Jogador
FOR EACH ROW
EXECUTE FUNCTION fn_validar_jogador_tipo();

CREATE OR REPLACE FUNCTION fn_validar_arbitro_tipo()
RETURNS TRIGGER AS $$
DECLARE
    v_tipo CHAR(1);
BEGIN
    SELECT TipoPart INTO v_tipo
    FROM Participante
    WHERE NumAssoc = NEW.NumArb;

    IF v_tipo IS DISTINCT FROM 'A' THEN
        RAISE EXCEPTION 'Participante % não é do tipo Árbitro (TipoPart = ''%'') e não pode arbitrar o jogo %.',
            NEW.NumArb, v_tipo, NEW.CodJogo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_jogo_validar_arbitro_tipo
BEFORE INSERT OR UPDATE OF NumArb ON Jogo
FOR EACH ROW
EXECUTE FUNCTION fn_validar_arbitro_tipo();

CREATE OR REPLACE FUNCTION fn_validar_mudanca_tipo_participante()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.TipoPart <> NEW.TipoPart THEN
        IF NEW.TipoPart = 'A' AND EXISTS (SELECT 1 FROM Jogador WHERE NumAssoc = NEW.NumAssoc) THEN
            RAISE EXCEPTION 'Não é possível alterar TipoPart do participante % para ''A'' enquanto ele constar em Jogador.',
                NEW.NumAssoc;
        END IF;
        IF NEW.TipoPart = 'J' AND EXISTS (SELECT 1 FROM Jogo WHERE NumArb = NEW.NumAssoc) THEN
            RAISE EXCEPTION 'Não é possível alterar TipoPart do participante % para ''J'' enquanto ele arbitrar jogos.',
                NEW.NumAssoc;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_participante_mudanca_tipo
BEFORE UPDATE OF TipoPart ON Participante
FOR EACH ROW
EXECUTE FUNCTION fn_validar_mudanca_tipo_participante();

-- ============================================================================
-- 3. RESTRIÇÃO 1: Todo jogo deve ter EXATAMENTE dois jogadores.
-- (Máximo 2 garantido por UQ_JOGA_COR + CK_JOGA_COR; exatamente 2 garantido
-- ao final da transação por CONSTRAINT TRIGGER DEFERRABLE INITIALLY DEFERRED.)
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r1_exatamente_dois_jogadores()
RETURNS TRIGGER AS $$
DECLARE
    v_codjogo INTEGER;
    v_qtd     INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'jogo' THEN
        v_codjogo := NEW.CodJogo;
    ELSIF TG_OP = 'DELETE' THEN
        v_codjogo := OLD.CodJogo;
    ELSE
        v_codjogo := NEW.CodJogo;
    END IF;

    -- Se o jogo foi excluído na mesma transação (ex.: DELETE FROM Jogo com CASCADE), não valida
    IF NOT EXISTS (SELECT 1 FROM Jogo WHERE CodJogo = v_codjogo) THEN
        RETURN NULL;
    END IF;

    SELECT COUNT(*) INTO v_qtd
    FROM Joga
    WHERE CodJogo = v_codjogo;

    IF v_qtd <> 2 THEN
        RAISE EXCEPTION 'Restrição 1 violada: o jogo % deve ter exatamente 2 jogadores (atual: %).',
            v_codjogo, v_qtd;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_r1_jogo_dois_jogadores
AFTER INSERT ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r1_exatamente_dois_jogadores();

CREATE CONSTRAINT TRIGGER trg_r1_joga_dois_jogadores
AFTER INSERT OR UPDATE OF CodJogo OR DELETE ON Joga
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r1_exatamente_dois_jogadores();

-- ============================================================================
-- 4. RESTRIÇÃO 2: Um árbitro não pode arbitrar jogos de jogadores do mesmo país.
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r2_arbitro_mesmo_pais_joga()
RETURNS TRIGGER AS $$
DECLARE
    v_pais_jogador INTEGER;
    v_pais_arbitro INTEGER;
    v_num_arb      INTEGER;
BEGIN
    SELECT p.CodPais INTO v_pais_jogador
    FROM Participante p
    WHERE p.NumAssoc = NEW.NumJogador;

    SELECT j.NumArb, pa.CodPais INTO v_num_arb, v_pais_arbitro
    FROM Jogo j
    JOIN Participante pa ON pa.NumAssoc = j.NumArb
    WHERE j.CodJogo = NEW.CodJogo;

    IF v_pais_jogador = v_pais_arbitro THEN
        RAISE EXCEPTION 'Restrição 2 violada: o árbitro % (país %) não pode arbitrar o jogador % do mesmo país no jogo %.',
            v_num_arb, v_pais_arbitro, NEW.NumJogador, NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r2_joga_arbitro_pais
BEFORE INSERT OR UPDATE OF CodJogo, NumJogador ON Joga
FOR EACH ROW
EXECUTE FUNCTION fn_r2_arbitro_mesmo_pais_joga();

CREATE OR REPLACE FUNCTION fn_r2_arbitro_mesmo_pais_jogo()
RETURNS TRIGGER AS $$
DECLARE
    v_pais_arbitro INTEGER;
BEGIN
    SELECT CodPais INTO v_pais_arbitro
    FROM Participante
    WHERE NumAssoc = NEW.NumArb;

    IF EXISTS (
        SELECT 1
        FROM Joga jg
        JOIN Participante pj ON pj.NumAssoc = jg.NumJogador
        WHERE jg.CodJogo = NEW.CodJogo
          AND pj.CodPais = v_pais_arbitro
    ) THEN
        RAISE EXCEPTION 'Restrição 2 violada: o novo árbitro % (país %) possui o mesmo país de um jogador do jogo %.',
            NEW.NumArb, v_pais_arbitro, NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r2_jogo_arbitro_pais
BEFORE UPDATE OF NumArb ON Jogo
FOR EACH ROW
EXECUTE FUNCTION fn_r2_arbitro_mesmo_pais_jogo();

CREATE OR REPLACE FUNCTION fn_r2_mudanca_pais_participante()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.CodPais <> NEW.CodPais THEN
        -- Se for jogador, verificar se algum jogo dele tem árbitro do novo país
        IF NEW.TipoPart = 'J' AND EXISTS (
            SELECT 1
            FROM Joga jg
            JOIN Jogo jo ON jo.CodJogo = jg.CodJogo
            JOIN Participante pa ON pa.NumAssoc = jo.NumArb
            WHERE jg.NumJogador = NEW.NumAssoc
              AND pa.CodPais = NEW.CodPais
        ) THEN
            RAISE EXCEPTION 'Restrição 2 violada: alterar o país do jogador % conflita com o país do árbitro de um jogo existente.',
                NEW.NumAssoc;
        END IF;

        -- Se for árbitro, verificar se algum jogo arbitrado tem jogador do novo país
        IF NEW.TipoPart = 'A' AND EXISTS (
            SELECT 1
            FROM Jogo jo
            JOIN Joga jg ON jg.CodJogo = jo.CodJogo
            JOIN Participante pj ON pj.NumAssoc = jg.NumJogador
            WHERE jo.NumArb = NEW.NumAssoc
              AND pj.CodPais = NEW.CodPais
        ) THEN
            RAISE EXCEPTION 'Restrição 2 violada: alterar o país do árbitro % conflita com o país de um jogador de um jogo existente.',
                NEW.NumAssoc;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r2_participante_mudanca_pais
BEFORE UPDATE OF CodPais ON Participante
FOR EACH ROW
EXECUTE FUNCTION fn_r2_mudanca_pais_participante();

-- ============================================================================
-- 5. RESTRIÇÃO 3: Todo participante (árbitro ou jogador) deve participar de
-- pelo menos um jogo.
-- (Validado no COMMIT via CONSTRAINT TRIGGER DEFERRABLE INITIALLY DEFERRED.)
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r3_participante_minimo_um_jogo()
RETURNS TRIGGER AS $$
DECLARE
    v_numassoc INTEGER;
    v_tipo     CHAR(1);
BEGIN
    IF TG_TABLE_NAME = 'participante' THEN
        v_numassoc := NEW.NumAssoc;
    ELSIF TG_TABLE_NAME = 'joga' THEN
        v_numassoc := OLD.NumJogador;
    ELSIF TG_TABLE_NAME = 'jogo' THEN
        v_numassoc := OLD.NumArb;
    END IF;

    -- Se o participante foi excluído na mesma transação, não valida
    SELECT TipoPart INTO v_tipo
    FROM Participante
    WHERE NumAssoc = v_numassoc;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    IF v_tipo = 'J' THEN
        IF NOT EXISTS (SELECT 1 FROM Joga WHERE NumJogador = v_numassoc) THEN
            RAISE EXCEPTION 'Restrição 3 violada: o jogador % deve participar de pelo menos um jogo.',
                v_numassoc;
        END IF;
    ELSIF v_tipo = 'A' THEN
        IF NOT EXISTS (SELECT 1 FROM Jogo WHERE NumArb = v_numassoc) THEN
            RAISE EXCEPTION 'Restrição 3 violada: o árbitro % deve arbitrar pelo menos um jogo.',
                v_numassoc;
        END IF;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_r3_participante_jogo
AFTER INSERT OR UPDATE OF TipoPart ON Participante
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r3_participante_minimo_um_jogo();

CREATE CONSTRAINT TRIGGER trg_r3_joga_remove_participacao
AFTER DELETE OR UPDATE OF NumJogador ON Joga
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r3_participante_minimo_um_jogo();

CREATE CONSTRAINT TRIGGER trg_r3_jogo_remove_arbitragem
AFTER DELETE OR UPDATE OF NumArb ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r3_participante_minimo_um_jogo();

-- ============================================================================
-- 6. RESTRIÇÃO 4: O número de entradas vendidas não pode extrapolar a
-- capacidade do salão onde se realiza o jogo.
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r4_entradas_capacidade_jogo()
RETURNS TRIGGER AS $$
DECLARE
    v_capacidade INTEGER;
BEGIN
    SELECT Capacidade INTO v_capacidade
    FROM Salao
    WHERE IdSal = NEW.IdSal;

    IF NEW.EntrVend > v_capacidade THEN
        RAISE EXCEPTION 'Restrição 4 violada: entradas vendidas (%) excedem a capacidade (%) do salão % no jogo %.',
            NEW.EntrVend, v_capacidade, NEW.IdSal, NEW.CodJogo;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r4_jogo_entradas_capacidade
BEFORE INSERT OR UPDATE OF EntrVend, IdSal ON Jogo
FOR EACH ROW
EXECUTE FUNCTION fn_r4_entradas_capacidade_jogo();

CREATE OR REPLACE FUNCTION fn_r4_salao_reducao_capacidade()
RETURNS TRIGGER AS $$
DECLARE
    v_max_entradas INTEGER;
BEGIN
    SELECT COALESCE(MAX(EntrVend), 0) INTO v_max_entradas
    FROM Jogo
    WHERE IdSal = NEW.IdSal;

    IF NEW.Capacidade < v_max_entradas THEN
        RAISE EXCEPTION 'Restrição 4 violada: a nova capacidade (%) do salão % é menor que o máximo de entradas já vendidas (%).',
            NEW.Capacidade, NEW.IdSal, v_max_entradas;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r4_salao_capacidade
BEFORE UPDATE OF Capacidade ON Salao
FOR EACH ROW
EXECUTE FUNCTION fn_r4_salao_reducao_capacidade();

-- ============================================================================
-- 7. RESTRIÇÃO 5: Todo jogo deve ter pelo menos um movimento.
-- (Validado no COMMIT via CONSTRAINT TRIGGER DEFERRABLE INITIALLY DEFERRED.)
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r5_jogo_minimo_um_movimento()
RETURNS TRIGGER AS $$
DECLARE
    v_codjogo INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'jogo' THEN
        v_codjogo := NEW.CodJogo;
    ELSE
        v_codjogo := OLD.CodJogo;
    END IF;

    -- Se o jogo foi excluído na mesma transação, não valida
    IF NOT EXISTS (SELECT 1 FROM Jogo WHERE CodJogo = v_codjogo) THEN
        RETURN NULL;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Movimento WHERE CodJogo = v_codjogo) THEN
        RAISE EXCEPTION 'Restrição 5 violada: o jogo % deve possuir pelo menos um movimento.',
            v_codjogo;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_r5_jogo_movimento
AFTER INSERT ON Jogo
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r5_jogo_minimo_um_movimento();

CREATE CONSTRAINT TRIGGER trg_r5_movimento_delete
AFTER DELETE OR UPDATE OF CodJogo ON Movimento
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_r5_jogo_minimo_um_movimento();

-- ============================================================================
-- 8. RESTRIÇÃO 6: Um jogador não pode jogar contra si mesmo.
-- Já garantida estruturalmente pela PK (CodJogo, NumJogador) em Joga.
-- O trigger abaixo complementa a PK com uma mensagem de erro de domínio clara.
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_r6_jogador_contra_si_mesmo()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Joga
        WHERE CodJogo = NEW.CodJogo
          AND NumJogador = NEW.NumJogador
          AND (TG_OP = 'INSERT' OR Cor <> OLD.Cor)
    ) THEN
        RAISE EXCEPTION 'Restrição 6 violada: o jogador % não pode jogar contra si mesmo no jogo %.',
            NEW.NumJogador, NEW.CodJogo;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_r6_joga_contra_si_mesmo
BEFORE INSERT OR UPDATE OF CodJogo, NumJogador ON Joga
FOR EACH ROW
EXECUTE FUNCTION fn_r6_jogador_contra_si_mesmo();

-- ============================================================================
-- 9. RESTRIÇÃO 7: Em uma sala (salão), apenas um jogo por dia.
-- Garantida estruturalmente na tabela Jogo pela restrição:
--   CONSTRAINT uq_jogo_salao_dia UNIQUE (IdSal, DiaJorn, MesJorn, AnoJorn)
-- ============================================================================
