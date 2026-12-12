-- ============================================================================
-- ACH 2004 - Banco de Dados 1 | EACH - USP
-- As 5 Consultas SQL da Parte 3
-- ============================================================================

-- ----------------------------------------------------------------------------
-- CONSULTA 1:
-- Qual foi o hotel onde mais jogos foram realizados e quantos foram?
-- (Usa CTE + MAX para contemplar corretamente eventuais empates.)
-- ----------------------------------------------------------------------------
WITH contagem_hotel AS (
    SELECT s.NomeHotel,
           COUNT(jg.CodJogo) AS TotalJogos
    FROM Jogo jg
    JOIN Salao s ON s.IdSal = jg.IdSal
    GROUP BY s.NomeHotel
)
SELECT NomeHotel, TotalJogos
FROM contagem_hotel
WHERE TotalJogos = (SELECT MAX(TotalJogos) FROM contagem_hotel)
ORDER BY NomeHotel;

-- ----------------------------------------------------------------------------
-- CONSULTA 2:
-- Quais árbitros (nome e país) arbitraram jogos para jogadores do Brasil?
-- (No programa Java, 'Brasil' é parametrizável pela variável X.)
-- ----------------------------------------------------------------------------
SELECT DISTINCT
       pa.NomeAssoc AS NomeArbitro,
       pais_arb.NomePais AS PaisArbitro
FROM Jogo jg
JOIN Participante pa      ON pa.NumAssoc = jg.NumArb
JOIN Pais pais_arb        ON pais_arb.NumPais = pa.CodPais
JOIN Joga j               ON j.CodJogo = jg.CodJogo
JOIN Participante pj      ON pj.NumAssoc = j.NumJogador
JOIN Pais pais_jog        ON pais_jog.NumPais = pj.CodPais
WHERE pais_jog.NomePais = 'Brasil'
ORDER BY pa.NomeAssoc;

-- ----------------------------------------------------------------------------
-- CONSULTA 3:
-- Quais jogadores jogaram somente em jogos localizados em hotéis onde estavam
-- acomodados?
-- (Verifica tanto o hotel do salão do jogo quanto se a data do jogo está
-- dentro do período [DataEntrada, DataSaida] da acomodação do jogador.)
-- ----------------------------------------------------------------------------
SELECT p.NumAssoc,
       p.NomeAssoc AS NomeJogador
FROM Jogador jog
JOIN Participante p ON p.NumAssoc = jog.NumAssoc
WHERE EXISTS (
    SELECT 1
    FROM Joga j0
    WHERE j0.NumJogador = jog.NumAssoc
)
AND NOT EXISTS (
    SELECT 1
    FROM Joga j
    JOIN Jogo jg ON jg.CodJogo = j.CodJogo
    JOIN Salao s ON s.IdSal = jg.IdSal
    WHERE j.NumJogador = jog.NumAssoc
      AND NOT EXISTS (
          SELECT 1
          FROM Acomoda a
          WHERE a.NumAssoc = jog.NumAssoc
            AND a.NomeHotel = s.NomeHotel
            AND MAKE_DATE(jg.AnoJorn, jg.MesJorn, jg.DiaJorn)
                BETWEEN a.DataEntrada AND a.DataSaida
      )
)
ORDER BY p.NomeAssoc;

-- ----------------------------------------------------------------------------
-- CONSULTA 4:
-- Lista os nomes dos participantes que tenham sido jogadores e árbitros
-- analisando todos os campeonatos.
-- (Combina o histórico em CampPart com o papel no campeonato atual em Participante.)
-- ----------------------------------------------------------------------------
WITH papeis_participante AS (
    SELECT NumAssoc,
           CASE WHEN TipoPart = 'J' THEN 'Jogador' ELSE 'Arbitro' END AS Papel
    FROM Participante
    UNION
    SELECT NumAssoc, TipoParticip AS Papel
    FROM CampPart
)
SELECT p.NumAssoc,
       p.NomeAssoc AS NomeParticipante
FROM Participante p
JOIN papeis_participante pp ON pp.NumAssoc = p.NumAssoc
GROUP BY p.NumAssoc, p.NomeAssoc
HAVING COUNT(DISTINCT pp.Papel) = 2
ORDER BY p.NomeAssoc;

-- ----------------------------------------------------------------------------
-- CONSULTA 5:
-- Faça uma listagem da programação dos jogos, indicando os jogos por hotel,
-- ordenados por data e nome/identificador do salão. A listagem deve indicar
-- o nome dos jogadores, o seu país e cor da peça, e o nome do árbitro e o seu país.
-- ----------------------------------------------------------------------------
SELECT h.NomeHotel,
       MAKE_DATE(jg.AnoJorn, jg.MesJorn, jg.DiaJorn) AS DataJogo,
       s.IdSal                                       AS Salao,
       jg.CodJogo,
       pb.NomeAssoc                                  AS JogadorBrancas,
       pais_b.NomePais                               AS PaisBrancas,
       'Brancas'                                     AS CorJogador1,
       pp.NomeAssoc                                  AS JogadorPretas,
       pais_p.NomePais                               AS PaisPretas,
       'Pretas'                                      AS CorJogador2,
       pa.NomeAssoc                                  AS NomeArbitro,
       pais_a.NomePais                               AS PaisArbitro
FROM Jogo jg
JOIN Salao s           ON s.IdSal = jg.IdSal
JOIN Hotel h           ON h.NomeHotel = s.NomeHotel
JOIN Participante pa   ON pa.NumAssoc = jg.NumArb
JOIN Pais pais_a       ON pais_a.NumPais = pa.CodPais
JOIN Joga jb           ON jb.CodJogo = jg.CodJogo AND jb.Cor = 'Brancas'
JOIN Participante pb   ON pb.NumAssoc = jb.NumJogador
JOIN Pais pais_b       ON pais_b.NumPais = pb.CodPais
JOIN Joga jp           ON jp.CodJogo = jg.CodJogo AND jp.Cor = 'Pretas'
JOIN Participante pp   ON pp.NumAssoc = jp.NumJogador
JOIN Pais pais_p       ON pais_p.NumPais = pp.CodPais
ORDER BY h.NomeHotel,
         DataJogo,
         s.IdSal,
         jg.CodJogo;
