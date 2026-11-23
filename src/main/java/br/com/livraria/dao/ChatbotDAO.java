package br.com.livraria.dao;

import br.com.livraria.dominio.*;
import br.com.livraria.util.Conexao;
import br.com.livraria.util.LogTransacaoUtil;

import java.sql.*;
import java.util.*;

public class ChatbotDAO {

    private final LivroDAO livroDAO = new LivroDAO();

    public ChatConversa obterUltimaOuCriarConversa(int clienteId) {
        String sql = "SELECT * FROM chat_conversas WHERE cliente_id = ? ORDER BY data_atualizacao DESC, id DESC LIMIT 1";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, clienteId);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    ChatConversa conv = mapearConversa(rs);
                    conv.setMensagens(listarMensagensPorConversa(conv.getId()));
                    return conv;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return criarNovaConversa(clienteId, "Atendimento com Recomendador");
    }

    public ChatConversa consultarConversaPorId(int conversaId, int clienteId) {
        String sql = "SELECT * FROM chat_conversas WHERE id = ? AND cliente_id = ?";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, conversaId);
            pst.setInt(2, clienteId);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    ChatConversa conv = mapearConversa(rs);
                    conv.setMensagens(listarMensagensPorConversa(conv.getId()));
                    return conv;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public ChatConversa criarNovaConversa(int clienteId, String titulo) {
        ChatConversa conv = new ChatConversa();
        conv.setClienteId(clienteId);
        conv.setTitulo(titulo != null && !titulo.trim().isEmpty() ? titulo.trim() : "Nova Conversa");

        String sql = "INSERT INTO chat_conversas (cliente_id, titulo) VALUES (?, ?)";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pst.setInt(1, clienteId);
            pst.setString(2, conv.getTitulo());
            pst.executeUpdate();
            try (ResultSet rs = pst.getGeneratedKeys()) {
                if (rs.next()) {
                    conv.setId(rs.getInt(1));
                }
            }
            conv.setDataCriacao(new java.util.Date());
            conv.setDataAtualizacao(new java.util.Date());
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return conv;
    }

    public List<ChatMensagem> listarMensagensPorConversa(int conversaId) {
        List<ChatMensagem> mensagens = new ArrayList<>();
        String sql = "SELECT m.*, f.id AS fb_id, f.avaliacao AS fb_avaliacao, f.comentario AS fb_comentario, "
                   + "f.incorporado_treino AS fb_incorporado, f.data_avaliacao AS fb_data "
                   + "FROM chat_mensagens m "
                   + "LEFT JOIN chat_feedback f ON f.mensagem_id = m.id "
                   + "WHERE m.conversa_id = ? "
                   + "ORDER BY m.id ASC";

        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, conversaId);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    ChatMensagem msg = new ChatMensagem();
                    msg.setId(rs.getInt("id"));
                    msg.setConversaId(rs.getInt("conversa_id"));
                    msg.setRemetente(rs.getString("remetente"));
                    msg.setConteudo(rs.getString("conteudo"));
                    msg.setLivrosRecomendadosIds(rs.getString("livros_recomendados_ids"));
                    msg.setModeloVersao(rs.getString("modelo_versao"));
                    Timestamp ts = rs.getTimestamp("data_envio");
                    if (ts != null) msg.setDataEnvio(new java.util.Date(ts.getTime()));

                    int fbId = rs.getInt("fb_id");
                    if (!rs.wasNull() && fbId > 0) {
                        ChatFeedback fb = new ChatFeedback();
                        fb.setId(fbId);
                        fb.setMensagemId(msg.getId());
                        fb.setAvaliacao(rs.getString("fb_avaliacao"));
                        fb.setComentario(rs.getString("fb_comentario"));
                        fb.setIncorporadoTreino(rs.getBoolean("fb_incorporado"));
                        Timestamp tsFb = rs.getTimestamp("fb_data");
                        if (tsFb != null) fb.setDataAvaliacao(new java.util.Date(tsFb.getTime()));
                        msg.setFeedback(fb);
                    }

                    List<Integer> livroIds = parseIds(msg.getLivrosRecomendadosIds());
                    if (!livroIds.isEmpty()) {
                        msg.setLivrosRecomendados(livroDAO.consultarPorIds(livroIds));
                    }

                    mensagens.add(msg);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return mensagens;
    }

    public ChatMensagem salvarMensagem(ChatMensagem msg) {
        String sql = "INSERT INTO chat_mensagens (conversa_id, remetente, conteudo, livros_recomendados_ids, modelo_versao) VALUES (?, ?, ?, ?, ?)";
        String sqlTouch = "UPDATE chat_conversas SET data_atualizacao = CURRENT_TIMESTAMP WHERE id = ?";

        try (Connection conn = Conexao.getConnection()) {
            try (PreparedStatement pst = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                pst.setInt(1, msg.getConversaId());
                pst.setString(2, msg.getRemetente());
                pst.setString(3, msg.getConteudo());
                pst.setString(4, msg.getLivrosRecomendadosIds());
                pst.setString(5, msg.getModeloVersao());
                pst.executeUpdate();
                try (ResultSet rs = pst.getGeneratedKeys()) {
                    if (rs.next()) {
                        msg.setId(rs.getInt(1));
                    }
                }
            }
            try (PreparedStatement pstTouch = conn.prepareStatement(sqlTouch)) {
                pstTouch.setInt(1, msg.getConversaId());
                pstTouch.executeUpdate();
            }
            msg.setDataEnvio(new java.util.Date());
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return msg;
    }

    public boolean registrarFeedback(int mensagemId, int clienteId, String avaliacao, String comentario) {
        // Verifica se a mensagem pertence ao cliente e é do ASSISTANT
        String sqlCheck = "SELECT m.id FROM chat_mensagens m "
                        + "JOIN chat_conversas c ON c.id = m.conversa_id "
                        + "WHERE m.id = ? AND c.cliente_id = ? AND m.remetente = 'ASSISTANT'";
        String sqlUpsert = "INSERT INTO chat_feedback (mensagem_id, cliente_id, avaliacao, comentario, incorporado_treino) "
                         + "VALUES (?, ?, ?, ?, 0) "
                         + "ON DUPLICATE KEY UPDATE "
                         + "avaliacao = VALUES(avaliacao), "
                         + "comentario = VALUES(comentario), "
                         + "incorporado_treino = 0, "
                         + "data_avaliacao = CURRENT_TIMESTAMP";

        try (Connection conn = Conexao.getConnection()) {
            try (PreparedStatement pstCheck = conn.prepareStatement(sqlCheck)) {
                pstCheck.setInt(1, mensagemId);
                pstCheck.setInt(2, clienteId);
                try (ResultSet rs = pstCheck.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }
                }
            }

            try (PreparedStatement pst = conn.prepareStatement(sqlUpsert)) {
                pst.setInt(1, mensagemId);
                pst.setInt(2, clienteId);
                pst.setString(3, avaliacao);
                pst.setString(4, comentario != null && !comentario.trim().isEmpty() ? comentario.trim() : null);
                pst.executeUpdate();
            }

            LogTransacaoUtil.registrar(
                "CLIENTE_ID_" + clienteId,
                "INSERT_OR_UPDATE",
                "ChatFeedback",
                "Mensagem #" + mensagemId + " avaliada como " + avaliacao
                    + (comentario != null && !comentario.trim().isEmpty() ? " (" + comentario.trim() + ")" : "")
            );
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<ChatFeedback> listarFeedbacksPorCliente(int clienteId, int limite) {
        List<ChatFeedback> lista = new ArrayList<>();
        String sql = "SELECT f.*, c.nome AS cliente_nome, m.conteudo AS resposta_assistente, "
                   + "(SELECT m2.conteudo FROM chat_mensagens m2 "
                   + " WHERE m2.conversa_id = m.conversa_id AND m2.remetente = 'USER' AND m2.id < m.id "
                   + " ORDER BY m2.id DESC LIMIT 1) AS pergunta_usuario "
                   + "FROM chat_feedback f "
                   + "JOIN clientes c ON c.id = f.cliente_id "
                   + "JOIN chat_mensagens m ON m.id = f.mensagem_id "
                   + "WHERE f.cliente_id = ? "
                   + "ORDER BY f.data_avaliacao DESC LIMIT ?";

        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setInt(1, clienteId);
            pst.setInt(2, limite);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    lista.add(mapearFeedback(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public List<ChatFeedback> listarTodosFeedbacksDetalhados() {
        List<ChatFeedback> lista = new ArrayList<>();
        String sql = "SELECT f.*, c.nome AS cliente_nome, m.conteudo AS resposta_assistente, "
                   + "(SELECT m2.conteudo FROM chat_mensagens m2 "
                   + " WHERE m2.conversa_id = m.conversa_id AND m2.remetente = 'USER' AND m2.id < m.id "
                   + " ORDER BY m2.id DESC LIMIT 1) AS pergunta_usuario "
                   + "FROM chat_feedback f "
                   + "JOIN clientes c ON c.id = f.cliente_id "
                   + "JOIN chat_mensagens m ON m.id = f.mensagem_id "
                   + "ORDER BY f.data_avaliacao DESC, f.id DESC";

        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                lista.add(mapearFeedback(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return lista;
    }

    public int contarFeedbacksPendentes() {
        String sql = "SELECT COUNT(*) FROM chat_feedback WHERE incorporado_treino = 0";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int contarVendasEfetivadas() {
        String sql = "SELECT COUNT(*) FROM pedidos WHERE status IN ('APROVADA', 'EM_TRANSPORTE', 'ENTREGUE')";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public VersaoModeloIA consultarVersaoAtiva() {
        String sql = "SELECT * FROM ia_versoes_modelo WHERE ativo = 1 ORDER BY id DESC LIMIT 1";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                return mapearVersao(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<VersaoModeloIA> listarVersoesModelo() {
        List<VersaoModeloIA> versoes = new ArrayList<>();
        String sql = "SELECT * FROM ia_versoes_modelo ORDER BY id DESC";
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql);
             ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                versoes.add(mapearVersao(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return versoes;
    }

    public void registrarNovaVersaoModelo(VersaoModeloIA v, boolean marcarFeedbacksIncorporados) {
        String sqlDesativar = "UPDATE ia_versoes_modelo SET ativo = 0";
        String sqlInserir = "INSERT INTO ia_versoes_modelo "
                          + "(versao, modelo_base, nome_modelo_ollama, total_exemplos_treino, qtd_vendas_usadas, qtd_feedbacks_usados, loss_inicial, loss_final, observacoes, ativo) "
                          + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1)";
        String sqlMarcarFb = "UPDATE chat_feedback SET incorporado_treino = 1 WHERE incorporado_treino = 0";

        try (Connection conn = Conexao.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement pstD = conn.prepareStatement(sqlDesativar)) {
                    pstD.executeUpdate();
                }
                try (PreparedStatement pstI = conn.prepareStatement(sqlInserir, Statement.RETURN_GENERATED_KEYS)) {
                    pstI.setString(1, v.getVersao());
                    pstI.setString(2, v.getModeloBase());
                    pstI.setString(3, v.getNomeModeloOllama());
                    pstI.setInt(4, v.getTotalExemplosTreino() != null ? v.getTotalExemplosTreino() : 0);
                    pstI.setInt(5, v.getQtdVendasUsadas() != null ? v.getQtdVendasUsadas() : 0);
                    pstI.setInt(6, v.getQtdFeedbacksUsados() != null ? v.getQtdFeedbacksUsados() : 0);
                    pstI.setBigDecimal(7, v.getLossInicial());
                    pstI.setBigDecimal(8, v.getLossFinal());
                    pstI.setString(9, v.getObservacoes());
                    pstI.executeUpdate();
                }
                if (marcarFeedbacksIncorporados) {
                    try (PreparedStatement pstFb = conn.prepareStatement(sqlMarcarFb)) {
                        pstFb.executeUpdate();
                    }
                }
                conn.commit();
                LogTransacaoUtil.registrar(
                    "ADMIN",
                    "INSERT",
                    "VersaoModeloIA",
                    "Nova versão registrada: " + v.getVersao() + " (" + v.getNomeModeloOllama() + ") | Loss final: " + v.getLossFinal()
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

    private ChatConversa mapearConversa(ResultSet rs) throws SQLException {
        ChatConversa c = new ChatConversa();
        c.setId(rs.getInt("id"));
        c.setClienteId(rs.getInt("cliente_id"));
        c.setTitulo(rs.getString("titulo"));
        Timestamp dc = rs.getTimestamp("data_criacao");
        Timestamp da = rs.getTimestamp("data_atualizacao");
        if (dc != null) c.setDataCriacao(new java.util.Date(dc.getTime()));
        if (da != null) c.setDataAtualizacao(new java.util.Date(da.getTime()));
        return c;
    }

    private ChatFeedback mapearFeedback(ResultSet rs) throws SQLException {
        ChatFeedback fb = new ChatFeedback();
        fb.setId(rs.getInt("id"));
        fb.setMensagemId(rs.getInt("mensagem_id"));
        fb.setClienteId(rs.getInt("cliente_id"));
        fb.setClienteNome(rs.getString("cliente_nome"));
        fb.setPerguntaUsuario(rs.getString("pergunta_usuario"));
        fb.setRespostaAssistente(rs.getString("resposta_assistente"));
        fb.setAvaliacao(rs.getString("avaliacao"));
        fb.setComentario(rs.getString("comentario"));
        fb.setIncorporadoTreino(rs.getBoolean("incorporado_treino"));
        Timestamp ts = rs.getTimestamp("data_avaliacao");
        if (ts != null) fb.setDataAvaliacao(new java.util.Date(ts.getTime()));
        return fb;
    }

    private VersaoModeloIA mapearVersao(ResultSet rs) throws SQLException {
        VersaoModeloIA v = new VersaoModeloIA();
        v.setId(rs.getInt("id"));
        v.setVersao(rs.getString("versao"));
        v.setModeloBase(rs.getString("modelo_base"));
        v.setNomeModeloOllama(rs.getString("nome_modelo_ollama"));
        v.setTotalExemplosTreino(rs.getInt("total_exemplos_treino"));
        v.setQtdVendasUsadas(rs.getInt("qtd_vendas_usadas"));
        v.setQtdFeedbacksUsados(rs.getInt("qtd_feedbacks_usados"));
        v.setLossInicial(rs.getBigDecimal("loss_inicial"));
        v.setLossFinal(rs.getBigDecimal("loss_final"));
        v.setObservacoes(rs.getString("observacoes"));
        v.setAtivo(rs.getBoolean("ativo"));
        Timestamp ts = rs.getTimestamp("data_treinamento");
        if (ts != null) v.setDataTreinamento(new java.util.Date(ts.getTime()));
        return v;
    }

    private List<Integer> parseIds(String csv) {
        List<Integer> ids = new ArrayList<>();
        if (csv == null || csv.trim().isEmpty()) return ids;
        for (String part : csv.split(",")) {
            try {
                int id = Integer.parseInt(part.trim());
                if (!ids.contains(id)) ids.add(id);
            } catch (NumberFormatException ignored) {}
        }
        return ids;
    }
}
