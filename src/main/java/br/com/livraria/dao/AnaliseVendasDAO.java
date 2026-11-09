package br.com.livraria.dao;

import br.com.livraria.dominio.Categoria;
import br.com.livraria.dominio.DadosVendaCategoria;
import br.com.livraria.util.Conexao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class AnaliseVendasDAO {

    public List<Categoria> consultarTodasCategorias() {
        List<Categoria> categorias = new ArrayList<>();
        String sql = "SELECT * FROM categorias ORDER BY nome ASC";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                categorias.add(new Categoria(rs.getInt("id"), rs.getString("nome")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categorias;
    }

    public List<DadosVendaCategoria> consultarVendasPorCategoriaEPeriodo(String dataInicio, String dataFim, List<Integer> categoriasIds) {
        List<DadosVendaCategoria> resultados = new ArrayList<>();

        if (categoriasIds == null || categoriasIds.isEmpty()) {
            return resultados;
        }

        StringBuilder inClause = new StringBuilder();
        for (int i = 0; i < categoriasIds.size(); i++) {
            inClause.append("?");
            if (i < categoriasIds.size() - 1) inClause.append(",");
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT ")
           .append("  c.id AS categoria_id, ")
           .append("  c.nome AS categoria_nome, ")
           .append("  DATE_FORMAT(p.data_pedido, '%Y-%m') AS periodo, ")
           .append("  SUM(ip.quantidade * ip.preco_unitario) AS total_vendas ")
           .append("FROM pedidos p ")
           .append("JOIN itens_pedido ip ON ip.pedido_id = p.id ")
           .append("JOIN livros l ON l.id = ip.livro_id ")
           .append("JOIN livros_categorias lc ON lc.livro_id = l.id ")
           .append("JOIN categorias c ON c.id = lc.categoria_id ")
           .append("WHERE p.status = 'ENTREGUE' ");

        if (dataInicio != null && !dataInicio.trim().isEmpty()) {
            sql.append("  AND p.data_pedido >= ? ");
        }
        if (dataFim != null && !dataFim.trim().isEmpty()) {
            sql.append("  AND p.data_pedido <= ? ");
        }

        sql.append("  AND c.id IN (").append(inClause).append(") ")
           .append("GROUP BY c.id, c.nome, DATE_FORMAT(p.data_pedido, '%Y-%m') ")
           .append("ORDER BY periodo ASC, c.nome ASC");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (dataInicio != null && !dataInicio.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataInicio.trim() + " 00:00:00");
            }
            if (dataFim != null && !dataFim.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataFim.trim() + " 23:59:59");
            }

            for (Integer catId : categoriasIds) {
                stmt.setInt(paramIndex++, catId);
            }

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    DadosVendaCategoria d = new DadosVendaCategoria(
                        rs.getInt("categoria_id"),
                        rs.getString("categoria_nome"),
                        rs.getString("periodo"),
                        rs.getBigDecimal("total_vendas")
                    );
                    resultados.add(d);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return resultados;
    }

    public int contarPedidosEntreguesPorPeriodoECategorias(String dataInicio, String dataFim, List<Integer> categoriasIds) {
        if (categoriasIds == null || categoriasIds.isEmpty()) {
            return 0;
        }

        StringBuilder inClause = new StringBuilder();
        for (int i = 0; i < categoriasIds.size(); i++) {
            inClause.append("?");
            if (i < categoriasIds.size() - 1) inClause.append(",");
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT COUNT(DISTINCT p.id) AS qtd_pedidos ")
           .append("FROM pedidos p ")
           .append("JOIN itens_pedido ip ON ip.pedido_id = p.id ")
           .append("JOIN livros l ON l.id = ip.livro_id ")
           .append("JOIN livros_categorias lc ON lc.livro_id = l.id ")
           .append("JOIN categorias c ON c.id = lc.categoria_id ")
           .append("WHERE p.status = 'ENTREGUE' ");

        if (dataInicio != null && !dataInicio.trim().isEmpty()) {
            sql.append("  AND p.data_pedido >= ? ");
        }
        if (dataFim != null && !dataFim.trim().isEmpty()) {
            sql.append("  AND p.data_pedido <= ? ");
        }

        sql.append("  AND c.id IN (").append(inClause).append(")");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (dataInicio != null && !dataInicio.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataInicio.trim() + " 00:00:00");
            }
            if (dataFim != null && !dataFim.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataFim.trim() + " 23:59:59");
            }
            for (Integer catId : categoriasIds) {
                stmt.setInt(paramIndex++, catId);
            }

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("qtd_pedidos");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public java.math.BigDecimal calcularFaturamentoEntreguePorPeriodoECategorias(String dataInicio, String dataFim, List<Integer> categoriasIds) {
        if (categoriasIds == null || categoriasIds.isEmpty()) {
            return java.math.BigDecimal.ZERO;
        }

        StringBuilder inClause = new StringBuilder();
        for (int i = 0; i < categoriasIds.size(); i++) {
            inClause.append("?");
            if (i < categoriasIds.size() - 1) inClause.append(",");
        }

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT COALESCE(SUM(ip.quantidade * ip.preco_unitario), 0) AS faturamento ")
           .append("FROM pedidos p ")
           .append("JOIN itens_pedido ip ON ip.pedido_id = p.id ")
           .append("JOIN livros l ON l.id = ip.livro_id ")
           .append("JOIN livros_categorias lc ON lc.livro_id = l.id ")
           .append("WHERE p.status = 'ENTREGUE' ");

        if (dataInicio != null && !dataInicio.trim().isEmpty()) {
            sql.append("  AND p.data_pedido >= ? ");
        }
        if (dataFim != null && !dataFim.trim().isEmpty()) {
            sql.append("  AND p.data_pedido <= ? ");
        }

        sql.append("  AND lc.categoria_id IN (").append(inClause).append(")");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            int paramIndex = 1;
            if (dataInicio != null && !dataInicio.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataInicio.trim() + " 00:00:00");
            }
            if (dataFim != null && !dataFim.trim().isEmpty()) {
                stmt.setString(paramIndex++, dataFim.trim() + " 23:59:59");
            }
            for (Integer catId : categoriasIds) {
                stmt.setInt(paramIndex++, catId);
            }

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    java.math.BigDecimal val = rs.getBigDecimal("faturamento");
                    return val != null ? val : java.math.BigDecimal.ZERO;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return java.math.BigDecimal.ZERO;
    }
}
