package br.com.livraria.dao;

import br.com.livraria.dominio.*;
import br.com.livraria.util.Conexao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TrocaDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        Troca troca = (Troca) entidade;
        String sqlTroca = "INSERT INTO trocas (pedido_id, cliente_id, tipo, status, motivo, descricao, valor_total, data_solicitacao) " +
                          "VALUES (?, ?, ?, ?, ?, ?, ?, NOW())";
        String sqlItem = "INSERT INTO itens_troca (troca_id, item_pedido_id, livro_id, quantidade, preco_unitario) " +
                         "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = Conexao.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement stmtTroca = conn.prepareStatement(sqlTroca, Statement.RETURN_GENERATED_KEYS)) {
                stmtTroca.setInt(1, troca.getPedidoId());
                stmtTroca.setInt(2, troca.getClienteId());
                stmtTroca.setString(3, troca.getTipo() != null ? troca.getTipo() : "ITEM");
                stmtTroca.setString(4, troca.getStatus() != null ? troca.getStatus() : "EM_TROCA");
                stmtTroca.setString(5, troca.getMotivo());
                stmtTroca.setString(6, troca.getDescricao());
                stmtTroca.setBigDecimal(7, troca.getValorTotal());
                stmtTroca.executeUpdate();

                try (ResultSet rs = stmtTroca.getGeneratedKeys()) {
                    if (rs.next()) {
                        troca.setId(rs.getInt(1));
                    }
                }

                if (troca.getItens() != null && !troca.getItens().isEmpty()) {
                    try (PreparedStatement stmtItem = conn.prepareStatement(sqlItem)) {
                        for (ItemTroca it : troca.getItens()) {
                            stmtItem.setInt(1, troca.getId());
                            stmtItem.setInt(2, it.getItemPedidoId());
                            stmtItem.setInt(3, it.getLivro().getId());
                            stmtItem.setInt(4, it.getQuantidade());
                            stmtItem.setBigDecimal(5, it.getPrecoUnitario());
                            stmtItem.addBatch();
                        }
                        stmtItem.executeBatch();
                    }
                }

                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void alterar(EntidadeDominio entidade) {
        Troca troca = (Troca) entidade;
        String sql = "UPDATE trocas SET status = ?, cupom_gerado_id = ?, data_atualizacao = NOW() WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, troca.getStatus());
            if (troca.getCupomGeradoId() != null) {
                stmt.setInt(2, troca.getCupomGeradoId());
            } else {
                stmt.setNull(2, Types.INTEGER);
            }
            stmt.setInt(3, troca.getId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public boolean autorizarTroca(int trocaId) {
        String sql = "UPDATE trocas SET status = 'TROCA_AUTORIZADA', data_atualizacao = NOW() WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, trocaId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean confirmarRecebimento(int trocaId, int cupomGeradoId) {
        String sql = "UPDATE trocas SET status = 'TROCADO', cupom_gerado_id = ?, data_atualizacao = NOW() WHERE id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cupomGeradoId);
            stmt.setInt(2, trocaId);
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
        Troca filtro = (Troca) entidade;
        Integer cid = filtro != null ? filtro.getClienteId() : null;
        String status = filtro != null ? filtro.getStatus() : null;
        Integer tid = filtro != null ? filtro.getId() : null;
        Integer pid = filtro != null ? filtro.getPedidoId() : null;
        return consultarComFiltros(tid, pid, cid, status, null, null);
    }

    public List<EntidadeDominio> consultarComFiltros(Integer id, Integer pedidoId, Integer clienteId, String status, String dataInicio, String dataFim) {
        List<EntidadeDominio> trocas = new ArrayList<>();

        StringBuilder sql = new StringBuilder("SELECT t.*, c.nome as nome_cliente, cp.codigo as cupom_codigo FROM trocas t ")
                .append("JOIN clientes c ON t.cliente_id = c.id ")
                .append("LEFT JOIN cupons cp ON t.cupom_gerado_id = cp.id ")
                .append("WHERE 1=1 ");

        if (id != null) {
            sql.append(" AND t.id = ").append(id);
        }
        if (pedidoId != null) {
            sql.append(" AND t.pedido_id = ").append(pedidoId);
        }
        if (clienteId != null) {
            sql.append(" AND t.cliente_id = ").append(clienteId);
        }
        if (status != null && !status.trim().isEmpty() && !status.equalsIgnoreCase("Todos")) {
            sql.append(" AND t.status = '").append(status.trim()).append("'");
        }
        if (dataInicio != null && !dataInicio.trim().isEmpty()) {
            sql.append(" AND t.data_solicitacao >= '").append(dataInicio.trim()).append(" 00:00:00'");
        }
        if (dataFim != null && !dataFim.trim().isEmpty()) {
            sql.append(" AND t.data_solicitacao <= '").append(dataFim.trim()).append(" 23:59:59'");
        }

        sql.append(" ORDER BY t.data_solicitacao DESC");

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString());
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Troca t = new Troca();
                t.setId(rs.getInt("id"));
                t.setPedidoId(rs.getInt("pedido_id"));
                t.setClienteId(rs.getInt("cliente_id"));
                t.setTipo(rs.getString("tipo"));
                t.setStatus(rs.getString("status"));
                t.setMotivo(rs.getString("motivo"));
                t.setDescricao(rs.getString("descricao"));
                t.setValorTotal(rs.getBigDecimal("valor_total"));
                
                int cgid = rs.getInt("cupom_gerado_id");
                if (!rs.wasNull()) {
                    t.setCupomGeradoId(cgid);
                    Cupom cupom = new Cupom();
                    cupom.setId(cgid);
                    cupom.setCodigo(rs.getString("cupom_codigo"));
                    t.setCupomGerado(cupom);
                }

                t.setDataSolicitacao(rs.getTimestamp("data_solicitacao"));
                t.setDataAtualizacao(rs.getTimestamp("data_atualizacao"));

                Cliente c = new Cliente();
                c.setId(t.getClienteId());
                c.setNome(rs.getString("nome_cliente"));
                t.setCliente(c);

                t.setItens(consultarItens(t.getId(), conn));
                trocas.add(t);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return trocas;
    }

    private List<ItemTroca> consultarItens(int trocaId, Connection conn) throws SQLException {
        List<ItemTroca> itens = new ArrayList<>();
        String sql = "SELECT it.*, l.titulo FROM itens_troca it JOIN livros l ON it.livro_id = l.id WHERE it.troca_id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, trocaId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    ItemTroca it = new ItemTroca();
                    it.setId(rs.getInt("id"));
                    it.setTrocaId(rs.getInt("troca_id"));
                    it.setItemPedidoId(rs.getInt("item_pedido_id"));
                    it.setQuantidade(rs.getInt("quantidade"));
                    it.setPrecoUnitario(rs.getBigDecimal("preco_unitario"));

                    Livro l = new Livro();
                    l.setId(rs.getInt("livro_id"));
                    l.setTitulo(rs.getString("titulo"));
                    it.setLivro(l);

                    itens.add(it);
                }
            }
        }
        return itens;
    }

    public Troca consultarPorId(int id) {
        List<EntidadeDominio> res = consultarComFiltros(id, null, null, null, null, null);
        return res.isEmpty() ? null : (Troca) res.get(0);
    }
}
