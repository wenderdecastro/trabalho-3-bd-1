package br.usp.each.xadrez;

import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Scanner;

/**
 * Programa com menu interativo em Java + PostgreSQL para o Trabalho Semestral (Parte 3)
 * ACH 2004 - Banco de Dados 1 | EACH - USP
 */
public class Main {

    public static void main(String[] args) {
        System.setOut(new PrintStream(System.out, true, StandardCharsets.UTF_8));
        System.setErr(new PrintStream(System.err, true, StandardCharsets.UTF_8));

        System.out.println("==================================================================");
        System.out.println("  CAMPEONATO DE XADREZ - EACH-USP | ACH 2004 (Banco de Dados 1)  ");
        System.out.println("  Trabalho Semestral - Parte 3 (PostgreSQL + Java JDBC)          ");
        System.out.println("==================================================================");

        if (!testarConexao()) {
            System.err.println("\nNão foi possível conectar ao PostgreSQL.");
            System.err.println("URL configurada: " + DatabaseConfig.getUrl());
            System.err.println("Dica: suba o banco com 'docker compose up -d' na pasta parte3/");
            System.err.println("ou configure as variáveis de ambiente DB_URL, DB_USER e DB_PASSWORD.");
            return;
        }

        XadrezDAO dao = new XadrezDAO();
        try (Scanner scanner = new Scanner(System.in, StandardCharsets.UTF_8)) {
            while (true) {
                exibirMenu();
                System.out.print("Escolha uma opção: ");
                String opcao = scanner.nextLine().trim();

                try {
                    switch (opcao) {
                        case "1" -> dao.executarConsulta1();
                        case "2" -> {
                            System.out.print("Informe o país dos jogadores (Enter para 'Brasil'): ");
                            String pais = scanner.nextLine().trim();
                            if (pais.isEmpty()) {
                                pais = "Brasil";
                            }
                            dao.executarConsulta2(pais);
                        }
                        case "3" -> dao.executarConsulta3();
                        case "4" -> dao.executarConsulta4();
                        case "5" -> {
                            System.out.print("Filtrar por nome do hotel (Enter para listar todos): ");
                            String hotel = scanner.nextLine().trim();
                            dao.executarConsulta5(hotel);
                        }
                        case "6" -> dao.testarTodasRestricoes();
                        case "7" -> {
                            dao.executarConsulta1();
                            dao.executarConsulta2("Brasil");
                            dao.executarConsulta3();
                            dao.executarConsulta4();
                            dao.executarConsulta5("");
                        }
                        case "0" -> {
                            System.out.println("Encerrando o programa. Até logo!");
                            return;
                        }
                        default -> System.out.println("Opção inválida. Tente novamente.");
                    }
                } catch (SQLException e) {
                    System.err.println("Erro SQL ao executar operação: " + e.getMessage());
                }
            }
        }
    }

    private static boolean testarConexao() {
        try (Connection conn = DatabaseConfig.getConnection()) {
            System.out.println("Conectado com sucesso a: " + DatabaseConfig.getUrl());
            return conn.isValid(3);
        } catch (SQLException e) {
            System.err.println("Detalhe do erro: " + e.getMessage());
            return false;
        }
    }

    private static void exibirMenu() {
        System.out.println("\n--------------------------- MENU ---------------------------------");
        System.out.println("1 - Consulta 1: Hotel com mais jogos realizados");
        System.out.println("2 - Consulta 2: Árbitros que arbitraram jogos de um país (padrão: Brasil)");
        System.out.println("3 - Consulta 3: Jogadores que jogaram somente onde estavam acomodados");
        System.out.println("4 - Consulta 4: Participantes que já foram jogadores e árbitros");
        System.out.println("5 - Consulta 5: Programação dos jogos por hotel, data e salão");
        System.out.println("6 - Testar TODAS as 7 restrições de integridade (triggers/constraints)");
        System.out.println("7 - Executar TODAS as 5 consultas em sequência");
        System.out.println("0 - Sair");
        System.out.println("------------------------------------------------------------------");
    }
}
