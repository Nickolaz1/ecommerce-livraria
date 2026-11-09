package br.com.livraria.dao;

import br.com.livraria.dominio.BloqueioEstoque;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.util.Conexao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class BloqueioEstoqueDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        BloqueioEstoque b = (BloqueioEstoque) entidade;
        bloquear(b.getSessionId(), b.getLivroId(), b.getQuantidade());
    }

    @Override
    public void alterar(EntidadeDominio entidade) {}

    @Override
    public void excluir(EntidadeDominio entidade) {
        BloqueioEstoque b = (BloqueioEstoque) entidade;
        if (b.getSessionId() != null && b.getLivroId() != null) {
            desbloquearSessaoELivro(b.getSessionId(), b.getLivroId());
        } else if (b.getSessionId() != null) {
            desbloquearSessao(b.getSessionId());
        }
    }

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        return new ArrayList<>();
    }

    public void bloquear(String sessionId, Integer livroId, Integer quantidade) {
        String sql = "INSERT INTO bloqueios_estoque (session_id, livro_id, quantidade, data_bloqueio) " +
                     "VALUES (?, ?, ?, NOW()) " +
                     "ON DUPLICATE KEY UPDATE quantidade = VALUES(quantidade), data_bloqueio = NOW()";
        
        // Como não há UNIQUE KEY composta declarada no schema para session_id + livro_id, fazemos DELETE + INSERT limpo:
        String sqlDelete = "DELETE FROM bloqueios_estoque WHERE session_id = ? AND livro_id = ?";
        String sqlInsert = "INSERT INTO bloqueios_estoque (session_id, livro_id, quantidade, data_bloqueio) VALUES (?, ?, ?, NOW())";

        try (Connection conn = Conexao.getConnection()) {
            try (PreparedStatement pDel = conn.prepareStatement(sqlDelete)) {
                pDel.setString(1, sessionId);
                pDel.setInt(2, livroId);
                pDel.executeUpdate();
            }
            try (PreparedStatement pIns = conn.prepareStatement(sqlInsert)) {
                pIns.setString(1, sessionId);
                pIns.setInt(2, livroId);
                pIns.setInt(3, quantidade);
                pIns.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void desbloquearSessaoELivro(String sessionId, Integer livroId) {
        String sql = "DELETE FROM bloqueios_estoque WHERE session_id = ? AND livro_id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, sessionId);
            pst.setInt(2, livroId);
            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void desbloquearSessao(String sessionId) {
        String sql = "DELETE FROM bloqueios_estoque WHERE session_id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, sessionId);
            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public int obterEstoqueDisponivel(Integer livroId, String sessionIdAtual) {
        String sqlEstoque = "SELECT quantidade_em_estoque FROM livros WHERE id = ?";
        String sqlBloqueadoOutros = "SELECT COALESCE(SUM(quantidade), 0) FROM bloqueios_estoque WHERE livro_id = ? AND session_id != ?";

        int estoqueFisico = 0;
        int bloqueadoOutros = 0;

        try (Connection conn = Conexao.getConnection()) {
            try (PreparedStatement pst = conn.prepareStatement(sqlEstoque)) {
                pst.setInt(1, livroId);
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) estoqueFisico = rs.getInt(1);
                }
            }
            try (PreparedStatement pst = conn.prepareStatement(sqlBloqueadoOutros)) {
                pst.setInt(1, livroId);
                pst.setString(2, sessionIdAtual != null ? sessionIdAtual : "");
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) bloqueadoOutros = rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return Math.max(0, estoqueFisico - bloqueadoOutros);
    }

    public boolean verificarExpirou(String sessionId, int segundosLimite) {
        String sql = "SELECT MAX(data_bloqueio) as ultimo_bloqueio FROM bloqueios_estoque WHERE session_id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, sessionId);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next() && rs.getTimestamp("ultimo_bloqueio") != null) {
                    long diffMillis = System.currentTimeMillis() - rs.getTimestamp("ultimo_bloqueio").getTime();
                    return diffMillis >= (segundosLimite * 1000L);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public void limparExpirados(int segundosLimite) {
        String sql = "DELETE FROM bloqueios_estoque WHERE TIMESTAMPDIFF(SECOND, data_bloqueio, NOW()) >= ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, segundosLimite);
            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
