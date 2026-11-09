package br.com.livraria.dao;

import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.util.Conexao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CupomDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        Cupom c = (Cupom) entidade;
        String sql = "INSERT INTO cupons (codigo, tipo, tipo_desconto, valor, validade, usado, cliente_id) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, c.getCodigo());
            stmt.setString(2, c.getTipo());
            stmt.setString(3, c.getTipoDesconto());
            stmt.setDouble(4, c.getValor());
            if (c.getValidade() != null) {
                stmt.setDate(5, new java.sql.Date(c.getValidade().getTime()));
            } else {
                stmt.setNull(5, Types.DATE);
            }
            stmt.setBoolean(6, c.getUsado() != null ? c.getUsado() : false);
            if (c.getClienteId() != null) {
                stmt.setInt(7, c.getClienteId());
            } else {
                stmt.setNull(7, Types.INTEGER);
            }
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    c.setId(rs.getInt(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void alterar(EntidadeDominio entidade) {
        Cupom c = (Cupom) entidade;
        String sql = "UPDATE cupons SET usado = ? WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setBoolean(1, c.getUsado());
            stmt.setInt(2, c.getId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void excluir(EntidadeDominio entidade) {}

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        List<EntidadeDominio> cupons = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT cp.*, cl.nome AS nome_cliente, cl.email AS email_cliente " +
            "FROM cupons cp LEFT JOIN clientes cl ON cp.cliente_id = cl.id WHERE 1=1"
        );
        
        Cupom filtro = (Cupom) entidade;
        if (filtro != null && filtro.getClienteId() != null) {
            sql.append(" AND (cp.cliente_id = ").append(filtro.getClienteId()).append(" OR cp.cliente_id IS NULL)");
        }
        if (filtro != null && filtro.getTipo() != null && !filtro.getTipo().trim().isEmpty()) {
            sql.append(" AND cp.tipo = '").append(filtro.getTipo().trim()).append("'");
        }
        if (filtro != null && filtro.getUsado() != null) {
            sql.append(" AND cp.usado = ").append(filtro.getUsado() ? "1" : "0");
        }

        sql.append(" ORDER BY cp.id DESC");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString());
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                cupons.add(mapearCupom(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cupons;
    }

    public List<Cupom> consultarAdmin(Integer clienteId, String tipo, String statusUso) {
        List<Cupom> cupons = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT cp.*, cl.nome AS nome_cliente, cl.email AS email_cliente " +
            "FROM cupons cp LEFT JOIN clientes cl ON cp.cliente_id = cl.id WHERE 1=1"
        );

        if (clienteId != null) {
            if (clienteId == -1) {
                sql.append(" AND cp.cliente_id IS NULL");
            } else {
                sql.append(" AND cp.cliente_id = ").append(clienteId);
            }
        }
        if (tipo != null && !tipo.trim().isEmpty()) {
            sql.append(" AND cp.tipo = '").append(tipo.trim()).append("'");
        }
        if ("DISPONIVEL".equalsIgnoreCase(statusUso)) {
            sql.append(" AND cp.usado = 0");
        } else if ("UTILIZADO".equalsIgnoreCase(statusUso)) {
            sql.append(" AND cp.usado = 1");
        }

        sql.append(" ORDER BY cp.id DESC");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString());
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                cupons.add(mapearCupom(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cupons;
    }

    private Cupom mapearCupom(ResultSet rs) throws SQLException {
        Cupom c = new Cupom();
        c.setId(rs.getInt("id"));
        c.setCodigo(rs.getString("codigo"));
        c.setTipo(rs.getString("tipo"));
        c.setTipoDesconto(rs.getString("tipo_desconto"));
        c.setValor(rs.getDouble("valor"));
        c.setValidade(rs.getDate("validade"));
        c.setUsado(rs.getBoolean("usado"));
        int cid = rs.getInt("cliente_id");
        if (!rs.wasNull()) {
            c.setClienteId(cid);
            Cliente cli = new Cliente();
            cli.setId(cid);
            try {
                cli.setNome(rs.getString("nome_cliente"));
                cli.setEmail(rs.getString("email_cliente"));
            } catch (SQLException ignored) {}
            c.setCliente(cli);
        }
        return c;
    }

    public Cupom consultarPorCodigo(String codigo) {
        if (codigo == null) return null;
        String sql = "SELECT cp.*, cl.nome AS nome_cliente, cl.email AS email_cliente " +
                     "FROM cupons cp LEFT JOIN clientes cl ON cp.cliente_id = cl.id WHERE cp.codigo = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, codigo.trim().toUpperCase());
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapearCupom(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public void marcarComoUsado(String codigo) {
        if (codigo == null) return;
        String sql = "UPDATE cupons SET usado = 1 WHERE codigo = ? AND id > 5";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, codigo.trim().toUpperCase());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
