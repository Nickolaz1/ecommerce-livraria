package br.com.livraria.dao;

import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Notificacao;
import br.com.livraria.util.Conexao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NotificacaoDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        Notificacao n = (Notificacao) entidade;
        String sql = "INSERT INTO notificacoes_cliente (cliente_id, titulo, mensagem, lida, data_criacao) VALUES (?, ?, ?, ?, NOW())";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, n.getClienteId());
            stmt.setString(2, n.getTitulo());
            stmt.setString(3, n.getMensagem());
            stmt.setBoolean(4, n.getLida() != null ? n.getLida() : false);
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    n.setId(rs.getInt(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void alterar(EntidadeDominio entidade) {
        Notificacao n = (Notificacao) entidade;
        String sql = "UPDATE notificacoes_cliente SET lida = ? WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setBoolean(1, n.getLida());
            stmt.setInt(2, n.getId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void excluir(EntidadeDominio entidade) {}

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        List<EntidadeDominio> lista = new ArrayList<>();
        Notificacao filtro = (Notificacao) entidade;
        StringBuilder sql = new StringBuilder("SELECT * FROM notificacoes_cliente WHERE 1=1");
        if (filtro != null && filtro.getClienteId() != null) {
            sql.append(" AND cliente_id = ").append(filtro.getClienteId());
        }
        sql.append(" ORDER BY data_criacao DESC");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString());
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Notificacao n = new Notificacao();
                n.setId(rs.getInt("id"));
                n.setClienteId(rs.getInt("cliente_id"));
                n.setTitulo(rs.getString("titulo"));
                n.setMensagem(rs.getString("mensagem"));
                n.setLida(rs.getBoolean("lida"));
                n.setDataCriacao(rs.getTimestamp("data_criacao"));
                lista.add(n);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }
}
