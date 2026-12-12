package br.usp.each.xadrez;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Configuração de conexão JDBC com o PostgreSQL.
 * Permite sobrescrever via variáveis de ambiente:
 *   DB_URL      (padrão: jdbc:postgresql://localhost:5432/xadrez_db)
 *   DB_USER     (padrão: xadrez_user)
 *   DB_PASSWORD (padrão: xadrez_password)
 */
public final class DatabaseConfig {

    private static final String DEFAULT_URL = "jdbc:postgresql://localhost:5432/xadrez_db";
    private static final String DEFAULT_USER = "xadrez_user";
    private static final String DEFAULT_PASSWORD = "xadrez_password";

    private DatabaseConfig() {
    }

    public static String getUrl() {
        return getEnvOrDefault("DB_URL", DEFAULT_URL);
    }

    public static String getUser() {
        return getEnvOrDefault("DB_USER", DEFAULT_USER);
    }

    public static String getPassword() {
        return getEnvOrDefault("DB_PASSWORD", DEFAULT_PASSWORD);
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(getUrl(), getUser(), getPassword());
    }

    private static String getEnvOrDefault(String key, String fallback) {
        String value = System.getenv(key);
        return (value == null || value.isBlank()) ? fallback : value.trim();
    }
}
