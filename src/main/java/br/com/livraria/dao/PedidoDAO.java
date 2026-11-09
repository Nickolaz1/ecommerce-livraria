package br.com.livraria.dao;

import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Pedido;
import br.com.livraria.dominio.ItemPedido;
import br.com.livraria.dominio.Livro;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.util.Conexao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class PedidoDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        Pedido pedido = (Pedido) entidade;
        String sqlPedido = "INSERT INTO pedidos (cliente_id, endereco_id, subtotal, frete, total, status, data_pedido) VALUES (?, ?, ?, ?, ?, ?, ?)";
        String sqlItem = "INSERT INTO itens_pedido (pedido_id, livro_id, quantidade, preco_unitario) VALUES (?, ?, ?, ?)";

        try (Connection conexao = Conexao.getConnection()) {
            conexao.setAutoCommit(false);
            
            try (PreparedStatement stmtPedido = conexao.prepareStatement(sqlPedido, java.sql.Statement.RETURN_GENERATED_KEYS)) {
                stmtPedido.setInt(1, pedido.getClienteId());
                stmtPedido.setInt(2, pedido.getEnderecoId());
                stmtPedido.setBigDecimal(3, pedido.getSubtotal());
                stmtPedido.setBigDecimal(4, pedido.getFrete());
                stmtPedido.setBigDecimal(5, pedido.getTotal());
                stmtPedido.setString(6, pedido.getStatus());
                if (pedido.getDataPedido() != null) {
                    stmtPedido.setTimestamp(7, new java.sql.Timestamp(pedido.getDataPedido().getTime()));
                } else {
                    stmtPedido.setTimestamp(7, new java.sql.Timestamp(System.currentTimeMillis()));
                }
                
                stmtPedido.executeUpdate();
                
                try (ResultSet rs = stmtPedido.getGeneratedKeys()) {
                    if (rs.next()) {
                        pedido.setId(rs.getInt(1));
                    }
                }
                
                if (pedido.getItens() != null && !pedido.getItens().isEmpty()) {
                    try (PreparedStatement stmtItem = conexao.prepareStatement(sqlItem)) {
                        for (ItemPedido item : pedido.getItens()) {
                            stmtItem.setInt(1, pedido.getId());
                            stmtItem.setInt(2, item.getLivro().getId());
                            stmtItem.setInt(3, item.getQuantidade());
                            stmtItem.setBigDecimal(4, item.getPrecoUnitario());
                            stmtItem.addBatch();
                        }
                        stmtItem.executeBatch();
                    }
                }
                
                conexao.commit();
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void alterar(EntidadeDominio entidade) {
        Pedido pedido = (Pedido) entidade;
        if (pedido.getId() != null && pedido.getStatus() != null) {
            atualizarStatus(pedido.getId(), pedido.getStatus());
        }
    }

    public boolean atualizarStatus(int pedidoId, String novoStatus) {
        String sql = "UPDATE pedidos SET status = ? WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, novoStatus);
            stmt.setInt(2, pedidoId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    @Override
    public void excluir(EntidadeDominio entidade) {}

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        List<EntidadeDominio> pedidos = new ArrayList<>();
        Pedido filtro = (Pedido) entidade;
        
        StringBuilder sql = new StringBuilder("SELECT p.*, c.nome as nome_cliente FROM pedidos p JOIN clientes c ON p.cliente_id = c.id WHERE 1=1");
        
        if (filtro != null) {
            if (filtro.getId() != null) {
                sql.append(" AND p.id = ").append(filtro.getId());
            }
            if (filtro.getClienteId() != null) {
                sql.append(" AND p.cliente_id = ").append(filtro.getClienteId());
            }
            if (filtro.getStatus() != null && !filtro.getStatus().trim().isEmpty() && !filtro.getStatus().equalsIgnoreCase("Todos")) {
                sql.append(" AND p.status = '").append(filtro.getStatus().trim()).append("'");
            }
        }
        
        sql.append(" ORDER BY p.data_pedido DESC");

        try (Connection conexao = Conexao.getConnection();
             PreparedStatement stmt = conexao.prepareStatement(sql.toString());
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Pedido p = new Pedido();
                p.setId(rs.getInt("id"));
                p.setClienteId(rs.getInt("cliente_id"));
                p.setEnderecoId(rs.getInt("endereco_id"));
                p.setSubtotal(rs.getBigDecimal("subtotal"));
                p.setFrete(rs.getBigDecimal("frete"));
                p.setTotal(rs.getBigDecimal("total"));
                p.setStatus(rs.getString("status"));
                
                Cliente cli = new Cliente();
                cli.setId(p.getClienteId());
                cli.setNome(rs.getString("nome_cliente"));
                p.setCliente(cli);
                
                java.sql.Timestamp dataTimestamp = rs.getTimestamp("data_pedido");
                if (dataTimestamp != null) {
                    p.setDataPedido(new java.util.Date(dataTimestamp.getTime()));
                }
                
                p.setItens(consultarItens(p.getId(), conexao));
                pedidos.add(p);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return pedidos;
    }

    private List<ItemPedido> consultarItens(Integer pedidoId, Connection conexao) throws SQLException {
        List<ItemPedido> itens = new ArrayList<>();
        String sql = "SELECT ip.*, l.titulo FROM itens_pedido ip JOIN livros l ON ip.livro_id = l.id WHERE ip.pedido_id = ?";
        
        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            stmt.setInt(1, pedidoId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    ItemPedido item = new ItemPedido();
                    item.setId(rs.getInt("id"));
                    item.setPedidoId(rs.getInt("pedido_id"));
                    item.setQuantidade(rs.getInt("quantidade"));
                    item.setPrecoUnitario(rs.getBigDecimal("preco_unitario"));
                    
                    Livro livro = new Livro();
                    livro.setId(rs.getInt("livro_id"));
                    livro.setTitulo(rs.getString("titulo"));
                    item.setLivro(livro);
                    
                    itens.add(item);
                }
            }
        }
        return itens;
    }

    public Pedido consultarPorId(int id) {
        Pedido filtro = new Pedido();
        filtro.setId(id);
        List<EntidadeDominio> resultados = consultar(filtro);
        if (resultados != null && !resultados.isEmpty()) {
            return (Pedido) resultados.get(0);
        }
        return null;
    }
}
