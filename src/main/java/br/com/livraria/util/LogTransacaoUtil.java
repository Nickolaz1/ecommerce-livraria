package br.com.livraria.util;

import java.sql.Connection;
import java.sql.PreparedStatement;

public class LogTransacaoUtil {

    public static void registrar(String usuarioResponsavel, String operacao, String entidade, String dadosAlterados) {
        String sql = "INSERT INTO logs_transacao (usuario_responsavel, operacao, entidade, dados_alterados, data_hora) VALUES (?, ?, ?, ?, NOW())";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, usuarioResponsavel != null ? usuarioResponsavel : "SISTEMA");
            stmt.setString(2, operacao);
            stmt.setString(3, entidade);
            stmt.setString(4, dadosAlterados);
            stmt.executeUpdate();
        } catch (Exception e) {
            // Log silencioso caso tabela ainda não exista
            System.out.println("[RNF0012-LOG] " + usuarioResponsavel + " | " + operacao + " | " + entidade + " | " + dadosAlterados);
        }
    }
}
