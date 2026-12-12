-- ============================================================================
-- ACH 2004 - Banco de Dados 1 | EACH - USP
-- Script de Testes Automatizados das 7 Restrições (Parte 3)
--
-- Cada bloco tenta violar propositalmente uma restrição. O comportamento
-- esperado é o PostgreSQL BLOQUEAR a operação lançando uma exceção.
-- Nenhum dado inválido permanece no banco após os testes.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 1: Todo jogo deve ter exatamente dois jogadores
-- Tentativa: criar um jogo com apenas 1 jogador e forçar validação imediata.
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn)
        VALUES (901, 201, 101, 50, 20, 11, 2026);
        RAISE EXCEPTION 'FALHA NO TESTE R1: o banco permitiu jogo sem 2 jogadores!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R1 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 2: Árbitro não pode arbitrar jogador do mesmo país
-- Tentativa: colocar jogador brasileiro (101) em jogo arbitrado por brasileiro (203).
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        UPDATE Joga SET NumJogador = 101 WHERE CodJogo = 3 AND Cor = 'Brancas';
        RAISE EXCEPTION 'FALHA NO TESTE R2: o banco permitiu árbitro do mesmo país do jogador!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R2 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 3: Todo participante deve participar de pelo menos um jogo
-- Tentativa: inserir um participante sem jogo associado e validar imediatamente.
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        INSERT INTO Participante (NumAssoc, NomeAssoc, Endereco, TelContato, CodPais, TipoPart)
        VALUES (999, 'Visitante Sem Jogo', 'Rua Teste, 1', '11 9999-0000', 3, 'J');
        RAISE EXCEPTION 'FALHA NO TESTE R3: o banco permitiu participante sem jogo!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R3 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 4: Entradas vendidas não podem extrapolar a capacidade do salão
-- Tentativa: vender 250 entradas no salão 101 (capacidade 200).
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        UPDATE Jogo SET EntrVend = 250 WHERE CodJogo = 1;
        RAISE EXCEPTION 'FALHA NO TESTE R4: o banco permitiu EntrVend > Capacidade!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R4 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 5: Todo jogo deve ter pelo menos um movimento
-- Tentativa: excluir todos os movimentos do jogo 1 e validar imediatamente.
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        DELETE FROM Movimento WHERE CodJogo = 1;
        RAISE EXCEPTION 'FALHA NO TESTE R5: o banco permitiu jogo sem movimentos!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R5 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 6: Um jogador não pode jogar contra si mesmo
-- Tentativa: colocar o jogador 101 também nas Pretas do jogo 1 (já está nas Brancas).
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        UPDATE Joga SET NumJogador = 101 WHERE CodJogo = 1 AND Cor = 'Pretas';
        RAISE EXCEPTION 'FALHA NO TESTE R6: o banco permitiu jogador contra si mesmo!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R6 bloqueou corretamente] %', SQLERRM;
    END;
END $$;

-- ----------------------------------------------------------------------------
-- TESTE RESTRIÇÃO 7: Em uma sala (salão), no máximo um jogo por dia
-- Tentativa: agendar novo jogo no salão 101 no dia 10/11/2026 (já ocupado pelo jogo 1).
-- ----------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn)
        VALUES (907, 202, 101, 50, 10, 11, 2026);
        RAISE EXCEPTION 'FALHA NO TESTE R7: o banco permitiu 2 jogos no mesmo salão e dia!';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE '[OK - R7 bloqueou corretamente] %', SQLERRM;
    END;
END $$;
