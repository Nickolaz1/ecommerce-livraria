package br.com.livraria.dao;

import br.com.livraria.dominio.Categoria;
import br.com.livraria.dominio.PreferenciaCliente;
import br.com.livraria.util.Conexao;
import br.com.livraria.util.LogTransacaoUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PreferenciaClienteDAO {

    public PreferenciaCliente consultarPorClienteId(int clienteId) {
        PreferenciaCliente pref = new PreferenciaCliente();
        pref.setClienteId(clienteId);

        String sql = "SELECT * FROM preferencias_cliente WHERE cliente_id = ?";
        String sqlCats = "SELECT c.id, c.nome FROM preferencias_cliente_categorias pcc "
                       + "JOIN categorias c ON c.id = pcc.categoria_id "
                       + "WHERE pcc.cliente_id = ? ORDER BY c.nome ASC";

        try (Connection conn = Conexao.getConnection()) {
            try (PreparedStatement pst = conn.prepareStatement(sql)) {
                pst.setInt(1, clienteId);
                try (ResultSet rs = pst.executeQuery()) {
                    if (rs.next()) {
                        pref.setId(rs.getInt("id"));
                        pref.setAutoresFavoritos(rs.getString("autores_favoritos"));
                        pref.setTemasInteresse(rs.getString("temas_interesse"));
                        pref.setEstiloLeitura(rs.getString("estilo_leitura"));
                        Timestamp ts = rs.getTimestamp("data_atualizacao");
                        if (ts != null) {
                            pref.setDataAtualizacao(new java.util.Date(ts.getTime()));
                        }
                    }
                }
            }

            List<Categoria> categorias = new ArrayList<>();
            try (PreparedStatement pstCat = conn.prepareStatement(sqlCats)) {
                pstCat.setInt(1, clienteId);
                try (ResultSet rsCat = pstCat.executeQuery()) {
                    while (rsCat.next()) {
                        categorias.add(new Categoria(rsCat.getInt("id"), rsCat.getString("nome")));
                    }
                }
            }
            pref.setCategoriasFavoritas(categorias);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return pref;
    }

    public void salvarOuAtualizar(PreferenciaCliente pref, List<Integer> categoriaIds) {
        String sqlUpsert = "INSERT INTO preferencias_cliente (cliente_id, autores_favoritos, temas_interesse, estilo_leitura) "
                         + "VALUES (?, ?, ?, ?) "
                         + "ON DUPLICATE KEY UPDATE "
                         + "autores_favoritos = VALUES(autores_favoritos), "
                         + "temas_interesse = VALUES(temas_interesse), "
                         + "estilo_leitura = VALUES(estilo_leitura), "
                         + "data_atualizacao = CURRENT_TIMESTAMP";
        String sqlDelCats = "DELETE FROM preferencias_cliente_categorias WHERE cliente_id = ?";
        String sqlInsCat = "INSERT INTO preferencias_cliente_categorias (cliente_id, categoria_id) VALUES (?, ?)";

        try (Connection conn = Conexao.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement pst = conn.prepareStatement(sqlUpsert)) {
                    pst.setInt(1, pref.getClienteId());
                    pst.setString(2, pref.getAutoresFavoritos());
                    pst.setString(3, pref.getTemasInteresse());
                    pst.setString(4, pref.getEstiloLeitura());
                    pst.executeUpdate();
                }

                try (PreparedStatement pstDel = conn.prepareStatement(sqlDelCats)) {
                    pstDel.setInt(1, pref.getClienteId());
                    pstDel.executeUpdate();
                }

                if (categoriaIds != null && !categoriaIds.isEmpty()) {
                    try (PreparedStatement pstIns = conn.prepareStatement(sqlInsCat)) {
                        for (Integer catId : categoriaIds) {
                            pstIns.setInt(1, pref.getClienteId());
                            pstIns.setInt(2, catId);
                            pstIns.addBatch();
                        }
                        pstIns.executeBatch();
                    }
                }

                conn.commit();
                LogTransacaoUtil.registrar(
                    "CLIENTE_ID_" + pref.getClienteId(),
                    "UPDATE",
                    "PreferenciaCliente",
                    "Categorias=" + categoriaIds + "; Autores=" + pref.getAutoresFavoritos()
                        + "; Temas=" + pref.getTemasInteresse() + "; Estilo=" + pref.getEstiloLeitura()
                );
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

    public List<Categoria> listarTodasCategorias() {
        List<Categoria> categorias = new ArrayList<>();
        String sql = "SELECT id, nome FROM categorias ORDER BY nome ASC";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                categorias.add(new Categoria(rs.getInt("id"), rs.getString("nome")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categorias;
    }
}
