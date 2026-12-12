package br.usp.each.xadrez;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Camada de acesso a dados responsável por executar:
 *  - As 5 consultas SQL exigidas na Parte 3;
 *  - Os 7 testes automatizados das restrições/triggers (em transações com rollback).
 */
public class XadrezDAO {

    /**
     * Consulta 1: Qual foi o hotel onde mais jogos foram realizados e quantos foram?
     */
    public void executarConsulta1() throws SQLException {
        String sql = """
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
                ORDER BY NomeHotel
                """;

        System.out.println("\n=== CONSULTA 1: Hotel onde mais jogos foram realizados ===");
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            System.out.printf("%-30s | %s%n", "Hotel", "Total de Jogos");
            System.out.println("-".repeat(48));
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-30s | %d%n",
                        rs.getString("NomeHotel"),
                        rs.getInt("TotalJogos"));
            }
            if (!encontrou) {
                System.out.println("Nenhum jogo encontrado.");
            }
        }
    }

    /**
     * Consulta 2: Quais árbitros (nome e país) arbitraram jogos para jogadores do país X?
     * (Padrão do enunciado: X = 'Brasil')
     */
    public void executarConsulta2(String nomePais) throws SQLException {
        String sql = """
                SELECT DISTINCT
                       pa.NomeAssoc      AS NomeArbitro,
                       pais_arb.NomePais AS PaisArbitro
                FROM Jogo jg
                JOIN Participante pa ON pa.NumAssoc = jg.NumArb
                JOIN Pais pais_arb   ON pais_arb.NumPais = pa.CodPais
                JOIN Joga j          ON j.CodJogo = jg.CodJogo
                JOIN Participante pj ON pj.NumAssoc = j.NumJogador
                JOIN Pais pais_jog   ON pais_jog.NumPais = pj.CodPais
                WHERE LOWER(pais_jog.NomePais) = LOWER(?)
                ORDER BY pa.NomeAssoc
                """;

        System.out.printf("%n=== CONSULTA 2: Árbitros que arbitraram jogos de jogadores do país '%s' ===%n", nomePais);
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nomePais);
            try (ResultSet rs = ps.executeQuery()) {
                System.out.printf("%-25s | %s%n", "Nome do Árbitro", "País do Árbitro");
                System.out.println("-".repeat(48));
                boolean encontrou = false;
                while (rs.next()) {
                    encontrou = true;
                    System.out.printf("%-25s | %s%n",
                            rs.getString("NomeArbitro"),
                            rs.getString("PaisArbitro"));
                }
                if (!encontrou) {
                    System.out.println("Nenhum árbitro encontrado para o país informado.");
                }
            }
        }
    }

    /**
     * Consulta 3: Quais jogadores jogaram somente em jogos localizados em hotéis
     * onde estavam acomodados?
     */
    public void executarConsulta3() throws SQLException {
        String sql = """
                SELECT p.NumAssoc,
                       p.NomeAssoc AS NomeJogador
                FROM Jogador jog
                JOIN Participante p ON p.NumAssoc = jog.NumAssoc
                WHERE EXISTS (
                    SELECT 1 FROM Joga j0 WHERE j0.NumJogador = jog.NumAssoc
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
                ORDER BY p.NomeAssoc
                """;

        System.out.println("\n=== CONSULTA 3: Jogadores que jogaram SOMENTE em hotéis onde estavam acomodados ===");
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            System.out.printf("%-10s | %s%n", "NumAssoc", "Nome do Jogador");
            System.out.println("-".repeat(42));
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-10d | %s%n",
                        rs.getInt("NumAssoc"),
                        rs.getString("NomeJogador"));
            }
            if (!encontrou) {
                System.out.println("Nenhum jogador atende ao critério.");
            }
        }
    }

    /**
     * Consulta 4: Lista os nomes dos participantes que tenham sido jogadores e árbitros
     * analisando todos os campeonatos.
     */
    public void executarConsulta4() throws SQLException {
        String sql = """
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
                ORDER BY p.NomeAssoc
                """;

        System.out.println("\n=== CONSULTA 4: Participantes que já foram Jogadores e Árbitros (todos os campeonatos) ===");
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            System.out.printf("%-10s | %s%n", "NumAssoc", "Nome do Participante");
            System.out.println("-".repeat(45));
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-10d | %s%n",
                        rs.getInt("NumAssoc"),
                        rs.getString("NomeParticipante"));
            }
            if (!encontrou) {
                System.out.println("Nenhum participante encontrado.");
            }
        }
    }

    /**
     * Consulta 5: Programação dos jogos por hotel, ordenados por data e salão,
     * exibindo jogadores (nome, país e cor) e árbitro (nome e país).
     * Aceita filtro opcional de hotel (parâmetro X; vazio = todos os hotéis).
     */
    public void executarConsulta5(String filtroHotel) throws SQLException {
        boolean filtrar = filtroHotel != null && !filtroHotel.isBlank();
        String sql = """
                SELECT h.NomeHotel,
                       MAKE_DATE(jg.AnoJorn, jg.MesJorn, jg.DiaJorn) AS DataJogo,
                       s.IdSal                                       AS Salao,
                       jg.CodJogo,
                       pb.NomeAssoc                                  AS JogadorBrancas,
                       pais_b.NomePais                               AS PaisBrancas,
                       pp.NomeAssoc                                  AS JogadorPretas,
                       pais_p.NomePais                               AS PaisPretas,
                       pa.NomeAssoc                                  AS NomeArbitro,
                       pais_a.NomePais                               AS PaisArbitro
                FROM Jogo jg
                JOIN Salao s         ON s.IdSal = jg.IdSal
                JOIN Hotel h         ON h.NomeHotel = s.NomeHotel
                JOIN Participante pa ON pa.NumAssoc = jg.NumArb
                JOIN Pais pais_a     ON pais_a.NumPais = pa.CodPais
                JOIN Joga jb         ON jb.CodJogo = jg.CodJogo AND jb.Cor = 'Brancas'
                JOIN Participante pb ON pb.NumAssoc = jb.NumJogador
                JOIN Pais pais_b     ON pais_b.NumPais = pb.CodPais
                JOIN Joga jp         ON jp.CodJogo = jg.CodJogo AND jp.Cor = 'Pretas'
                JOIN Participante pp ON pp.NumAssoc = jp.NumJogador
                JOIN Pais pais_p     ON pais_p.NumPais = pp.CodPais
                """ + (filtrar ? " WHERE LOWER(h.NomeHotel) LIKE LOWER(?) " : "") + """
                ORDER BY h.NomeHotel, DataJogo, s.IdSal, jg.CodJogo
                """;

        System.out.println("\n=== CONSULTA 5: Programação dos Jogos por Hotel (ordenado por Data e Salão) ===");
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (filtrar) {
                ps.setString(1, "%" + filtroHotel.trim() + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                String hotelAtual = "";
                boolean encontrou = false;
                while (rs.next()) {
                    encontrou = true;
                    String hotel = rs.getString("NomeHotel");
                    if (!hotel.equals(hotelAtual)) {
                        hotelAtual = hotel;
                        System.out.println("\nHotel: " + hotel);
                        System.out.printf("  %-10s | %-6s | %-4s | %-28s | %-28s | %-26s%n",
                                "Data", "Salão", "Jogo", "Brancas (País)", "Pretas (País)", "Árbitro (País)");
                        System.out.println("  " + "-".repeat(116));
                    }
                    String brancas = rs.getString("JogadorBrancas") + " (" + rs.getString("PaisBrancas") + ")";
                    String pretas = rs.getString("JogadorPretas") + " (" + rs.getString("PaisPretas") + ")";
                    String arbitro = rs.getString("NomeArbitro") + " (" + rs.getString("PaisArbitro") + ")";
                    System.out.printf("  %-10s | %-6d | %-4d | %-28s | %-28s | %-26s%n",
                            rs.getDate("DataJogo").toString(),
                            rs.getInt("Salao"),
                            rs.getInt("CodJogo"),
                            brancas,
                            pretas,
                            arbitro);
                }
                if (!encontrou) {
                    System.out.println("Nenhum jogo encontrado.");
                }
            }
        }
    }

    /**
     * Executa testes automatizados das 7 restrições de integridade.
     * Cada teste roda em uma transação isolada com rollback ao final,
     * preservando integralmente os dados do banco.
     */
    public void testarTodasRestricoes() {
        System.out.println("\n=== TESTE DAS 7 RESTRIÇÕES DE INTEGRIDADE (TRIGGERS / CONSTRAINTS) ===");

        testarRestricao(
                "R1 - Todo jogo deve ter exatamente 2 jogadores",
                new String[]{
                        "INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES (901, 201, 101, 50, 20, 11, 2026)",
                        "INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (901, 101, 'Brancas')",
                        "INSERT INTO Movimento (CodJogo, IdMov, Jogada, Comentario) VALUES (901, 1, '1. e4', 'Teste')"
                },
                true
        );

        testarRestricao(
                "R2 - Árbitro não pode arbitrar jogador do mesmo país",
                new String[]{
                        "UPDATE Joga SET NumJogador = 101 WHERE CodJogo = 3 AND Cor = 'Brancas'"
                },
                false
        );

        testarRestricao(
                "R3 - Todo participante deve participar de pelo menos 1 jogo",
                new String[]{
                        "INSERT INTO Participante (NumAssoc, NomeAssoc, Endereco, TelContato, CodPais, TipoPart) VALUES (999, 'Sem Jogo', 'Rua X', '11 9999-0000', 3, 'J')"
                },
                true
        );

        testarRestricao(
                "R4 - Entradas vendidas não podem exceder a capacidade do salão",
                new String[]{
                        "UPDATE Jogo SET EntrVend = 250 WHERE CodJogo = 1"
                },
                false
        );

        testarRestricao(
                "R5 - Todo jogo deve ter pelo menos 1 movimento",
                new String[]{
                        "DELETE FROM Movimento WHERE CodJogo = 1"
                },
                true
        );

        testarRestricao(
                "R6 - Um jogador não pode jogar contra si mesmo",
                new String[]{
                        "UPDATE Joga SET NumJogador = 101 WHERE CodJogo = 1 AND Cor = 'Pretas'"
                },
                false
        );

        testarRestricao(
                "R7 - Em uma sala (salão), no máximo 1 jogo por dia",
                new String[]{
                        "INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES (907, 202, 101, 50, 10, 11, 2026)"
                },
                false
        );
    }

    private void testarRestricao(String nome, String[] comandosSql, boolean deferredCommitCheck) {
        System.out.println("\n-> Testando: " + nome);
        try (Connection conn = DatabaseConfig.getConnection()) {
            conn.setAutoCommit(false);
            try (Statement st = conn.createStatement()) {
                for (String sql : comandosSql) {
                    st.executeUpdate(sql);
                }
                if (deferredCommitCheck) {
                    // Força a verificação dos CONSTRAINT TRIGGERS deferrable sem efetivar dados
                    st.execute("SET CONSTRAINTS ALL IMMEDIATE");
                }
                conn.rollback();
                System.out.println("   [FALHA] O banco permitiu a operação inválida!");
            } catch (SQLException ex) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
                String msg = ex.getMessage().split("\n")[0];
                System.out.println("   [OK - BLOQUEADO PELO POSTGRESQL] " + msg);
            }
        } catch (SQLException connEx) {
            System.out.println("   [ERRO DE CONEXÃO] " + connEx.getMessage());
        }
    }
}
