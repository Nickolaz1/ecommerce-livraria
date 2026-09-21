package br.com.livraria.dao;

import br.com.livraria.dominio.Bandeira;
import br.com.livraria.dominio.CartaoCredito;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Endereco;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.util.Conexao;
import br.com.livraria.util.SenhaUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class ClienteDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {
        Cliente cliente = (Cliente) entidade;
        Connection conn = null;
        PreparedStatement pst = null;

        try {
            conn = Conexao.getConnection();
            conn.setAutoCommit(false);

            // Inserir Cliente
            String sqlCliente = "INSERT INTO clientes (nome, genero, data_nascimento, cpf, tipo_telefone, ddd, numero_telefone, email, senha, ranking, ativo) "
                              + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pst = conn.prepareStatement(sqlCliente, Statement.RETURN_GENERATED_KEYS);
            pst.setString(1, cliente.getNome());
            pst.setString(2, cliente.getGenero());
            pst.setDate(3, new java.sql.Date(cliente.getDataNascimento().getTime()));
            pst.setString(4, cliente.getCpf());
            pst.setString(5, cliente.getTipoTelefone());
            pst.setString(6, cliente.getDdd());
            pst.setString(7, cliente.getNumeroTelefone());
            pst.setString(8, cliente.getEmail());
            pst.setString(9, SenhaUtil.hashSenha(cliente.getSenha()));
            pst.setInt(10, cliente.getRanking());
            pst.setBoolean(11, cliente.getAtivo());

            pst.executeUpdate();

            ResultSet rs = pst.getGeneratedKeys();
            int clienteId = 0;
            if (rs.next()) {
                clienteId = rs.getInt(1);
                cliente.setId(clienteId);
            }

            // Inserir Endereços
            String sqlEndereco = "INSERT INTO enderecos (cliente_id, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, tipo_endereco, frase_identificacao, preferencial) "
                               + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement pstEnd = conn.prepareStatement(sqlEndereco);
            for (Endereco e : cliente.getEnderecos()) {
                pstEnd.setInt(1, clienteId);
                pstEnd.setString(2, e.getTipoResidencia());
                pstEnd.setString(3, e.getTipoLogradouro());
                pstEnd.setString(4, e.getLogradouro());
                pstEnd.setString(5, e.getNumero());
                pstEnd.setString(6, e.getComplemento());
                pstEnd.setString(7, e.getBairro());
                pstEnd.setString(8, e.getCep());
                pstEnd.setString(9, e.getCidade());
                pstEnd.setString(10, e.getEstado());
                pstEnd.setString(11, e.getPais() != null && !e.getPais().isEmpty() ? e.getPais() : "Brasil");
                pstEnd.setString(12, e.getObservacoes());
                pstEnd.setString(13, e.getTipoEndereco());
                pstEnd.setString(14, e.getFraseIdentificacao());
                pstEnd.setBoolean(15, e.getPreferencial());
                pstEnd.executeUpdate();
            }

            // Inserir Cartões
            String sqlCartao = "INSERT INTO cartoes_credito (cliente_id, bandeira_id, numero, nome_impresso, validade, cvv, preferencial) "
                             + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement pstCar = conn.prepareStatement(sqlCartao);
            for (CartaoCredito c : cliente.getCartoes()) {
                pstCar.setInt(1, clienteId);
                // Busca ID da bandeira pelo nome ou cria uma genérica
                int bandeiraId = buscarBandeiraId(c.getBandeira().getNome(), conn);
                pstCar.setInt(2, bandeiraId);
                pstCar.setString(3, c.getNumero());
                pstCar.setString(4, c.getNomeImpresso());
                pstCar.setString(5, c.getValidade());
                pstCar.setString(6, c.getCvv());
                pstCar.setBoolean(7, c.getPreferencial());
                pstCar.executeUpdate();
            }

            conn.commit();
        } catch (Exception e) {
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException e1) {
                e1.printStackTrace();
            }
            e.printStackTrace();
            if (e.getMessage() != null && e.getMessage().contains("Duplicate entry")) {
                throw new RuntimeException("Já existe um cadastro com este E-mail ou CPF no sistema.");
            }
            throw new RuntimeException("Erro no banco de dados ao salvar cliente: " + e.getMessage(), e);
        } finally {
            try {
                if (pst != null) pst.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private int buscarBandeiraId(String nome, Connection conn) throws SQLException {
        String sql = "SELECT id FROM bandeiras WHERE nome = ?";
        PreparedStatement pst = conn.prepareStatement(sql);
        pst.setString(1, nome);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            return rs.getInt("id");
        }
        return 1; // Default
    }

    public List<Bandeira> consultarBandeiras() {
        List<Bandeira> bandeiras = new ArrayList<>();
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("SELECT * FROM bandeiras");
             ResultSet rs = pst.executeQuery()) {
            while (rs.next()) {
                Bandeira b = new Bandeira();
                b.setId(rs.getInt("id"));
                b.setNome(rs.getString("nome"));
                bandeiras.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bandeiras;
    }

    @Override
    public void alterar(EntidadeDominio entidade) {
        Cliente c = (Cliente) entidade;
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(
                "UPDATE clientes SET nome=?, email=?, tipo_telefone=?, ddd=?, numero_telefone=?, data_nascimento=?, genero=? WHERE id=?"
             )) {
            pst.setString(1, c.getNome());
            pst.setString(2, c.getEmail());
            pst.setString(3, c.getTipoTelefone());
            pst.setString(4, c.getDdd());
            pst.setString(5, c.getNumeroTelefone());
            pst.setDate(6, new java.sql.Date(c.getDataNascimento().getTime()));
            pst.setString(7, c.getGenero());
            pst.setInt(8, c.getId());
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao alterar dados do cliente", e);
        }
    }

        public void alterarPeloAdmin(Cliente c) {
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(
                "UPDATE clientes SET nome=?, email=?, cpf=?, tipo_telefone=?, ddd=?, numero_telefone=?, data_nascimento=?, genero=?, ativo=?, ranking=? WHERE id=?"
             )) {
            pst.setString(1, c.getNome());
            pst.setString(2, c.getEmail());
            pst.setString(3, c.getCpf());
            pst.setString(4, c.getTipoTelefone());
            pst.setString(5, c.getDdd());
            pst.setString(6, c.getNumeroTelefone());
            pst.setDate(7, new java.sql.Date(c.getDataNascimento().getTime()));
            pst.setString(8, c.getGenero());
            pst.setBoolean(9, c.getAtivo());
            pst.setInt(10, c.getRanking());
            pst.setInt(11, c.getId());
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao alterar dados do cliente pelo admin", e);
        }
    }

    @Override
    public void excluir(EntidadeDominio entidade) {
        Cliente cliente = (Cliente) entidade;
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("UPDATE clientes SET ativo = false WHERE id = ?")) {
            pst.setInt(1, cliente.getId());
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao inativar cliente", e);
        }
    }

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        List<EntidadeDominio> clientes = new ArrayList<>();
        Cliente filtro = (Cliente) entidade;
        
        StringBuilder sql = new StringBuilder("SELECT * FROM clientes WHERE 1=1");
        
        if (filtro.getNome() != null && !filtro.getNome().trim().isEmpty()) {
            sql.append(" AND (nome LIKE ? OR email LIKE ? OR cpf LIKE ?)");
        }
        if (filtro.getRanking() != null) {
            sql.append(" AND ranking = ?");
        }
        
        sql.append(" ORDER BY id DESC");
        
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(sql.toString())) {
            
            int p = 1;
            if (filtro.getNome() != null && !filtro.getNome().trim().isEmpty()) {
                String term = "%" + filtro.getNome() + "%";
                pst.setString(p++, term);
                pst.setString(p++, term);
                pst.setString(p++, term);
            }
            if (filtro.getRanking() != null) {
                pst.setInt(p++, filtro.getRanking());
            }

            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    Cliente c = new Cliente();
                    c.setId(rs.getInt("id"));
                    c.setNome(rs.getString("nome"));
                    c.setEmail(rs.getString("email"));
                    c.setCpf(rs.getString("cpf"));
                    c.setRanking(rs.getInt("ranking"));
                    c.setAtivo(rs.getBoolean("ativo"));
                    clientes.add(c);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao consultar clientes", e);
        }
        return clientes;
    }

    public Cliente consultarPorId(int id) {
        Cliente cliente = null;
        try (Connection conn = Conexao.getConnection()) {
            String sql = "SELECT * FROM clientes WHERE id = ?";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, id);
            ResultSet rs = pst.executeQuery();
            if (rs.next()) {
                cliente = new Cliente();
                cliente.setId(rs.getInt("id"));
                cliente.setNome(rs.getString("nome"));
                cliente.setEmail(rs.getString("email"));
                cliente.setCpf(rs.getString("cpf"));
                cliente.setTipoTelefone(rs.getString("tipo_telefone"));
                cliente.setDdd(rs.getString("ddd"));
                cliente.setNumeroTelefone(rs.getString("numero_telefone"));
                cliente.setDataNascimento(rs.getDate("data_nascimento"));
                cliente.setGenero(rs.getString("genero"));
                cliente.setSenha(rs.getString("senha"));
                cliente.setRanking(rs.getInt("ranking"));
                cliente.setAtivo(rs.getBoolean("ativo"));
                
                String sqlEnd = "SELECT * FROM enderecos WHERE cliente_id = ?";
                PreparedStatement pstEnd = conn.prepareStatement(sqlEnd);
                pstEnd.setInt(1, id);
                ResultSet rsEnd = pstEnd.executeQuery();
                while (rsEnd.next()) {
                    Endereco e = new Endereco();
                    e.setId(rsEnd.getInt("id"));
                    e.setTipoLogradouro(rsEnd.getString("tipo_logradouro"));
                    e.setLogradouro(rsEnd.getString("logradouro"));
                    e.setNumero(rsEnd.getString("numero"));
                    e.setComplemento(rsEnd.getString("complemento"));
                    e.setBairro(rsEnd.getString("bairro"));
                    e.setCep(rsEnd.getString("cep"));
                    e.setCidade(rsEnd.getString("cidade"));
                    e.setEstado(rsEnd.getString("estado"));
                    e.setPais(rsEnd.getString("pais"));
                    e.setObservacoes(rsEnd.getString("observacoes"));
                    e.setTipoEndereco(rsEnd.getString("tipo_endereco"));
                    e.setTipoResidencia(rsEnd.getString("tipo_residencia"));
                    e.setFraseIdentificacao(rsEnd.getString("frase_identificacao"));
                    e.setPreferencial(rsEnd.getBoolean("preferencial"));
                    cliente.getEnderecos().add(e);
                }
                
                String sqlCar = "SELECT c.*, b.nome as bandeira_nome FROM cartoes_credito c JOIN bandeiras b ON c.bandeira_id = b.id WHERE c.cliente_id = ?";
                PreparedStatement pstCar = conn.prepareStatement(sqlCar);
                pstCar.setInt(1, id);
                ResultSet rsCar = pstCar.executeQuery();
                while (rsCar.next()) {
                    CartaoCredito c = new CartaoCredito();
                    c.setId(rsCar.getInt("id"));
                    c.setNumero(rsCar.getString("numero"));
                    c.setNomeImpresso(rsCar.getString("nome_impresso"));
                    c.setValidade(rsCar.getString("validade"));
                    c.setCvv(rsCar.getString("cvv"));
                    c.setPreferencial(rsCar.getBoolean("preferencial"));
                    Bandeira b = new Bandeira();
                    b.setId(rsCar.getInt("bandeira_id"));
                    b.setNome(rsCar.getString("bandeira_nome"));
                    c.setBandeira(b);
                    cliente.getCartoes().add(c);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cliente;
    }

    
    public void alterarAdmin(Cliente cliente) {
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement(
                "UPDATE clientes SET nome=?, genero=?, data_nascimento=?, cpf=?, tipo_telefone=?, ddd=?, numero_telefone=?, email=?, ranking=?, ativo=? WHERE id=?")) {
            pst.setString(1, cliente.getNome());
            pst.setString(2, cliente.getGenero());
            pst.setDate(3, new java.sql.Date(cliente.getDataNascimento().getTime()));
            pst.setString(4, cliente.getCpf());
            pst.setString(5, cliente.getTipoTelefone());
            pst.setString(6, cliente.getDdd());
            pst.setString(7, cliente.getNumeroTelefone());
            pst.setString(8, cliente.getEmail());
            pst.setInt(9, cliente.getRanking());
            pst.setBoolean(10, cliente.getAtivo());
            pst.setInt(11, cliente.getId());
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao alterar cliente via Admin", e);
        }
    }

    public void alterarSenha(int idCliente, String novaSenha) {
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("UPDATE clientes SET senha = ? WHERE id = ?")) {
            pst.setString(1, novaSenha);
            pst.setInt(2, idCliente);
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao alterar senha", e);
        }
    }

    public void adicionarEndereco(Endereco e, int clienteId) {
        try (Connection conn = Conexao.getConnection()) {
            String sqlEnd = "INSERT INTO enderecos (cliente_id, tipo_residencia, tipo_logradouro, logradouro, numero, bairro, cep, cidade, estado, pais, observacoes, tipo_endereco, frase_identificacao, preferencial, complemento) "
                          + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement pstEnd = conn.prepareStatement(sqlEnd);
            pstEnd.setInt(1, clienteId);
            pstEnd.setString(2, e.getTipoResidencia());
            pstEnd.setString(3, e.getTipoLogradouro());
            pstEnd.setString(4, e.getLogradouro());
            pstEnd.setString(5, e.getNumero());
            pstEnd.setString(6, e.getBairro());
            pstEnd.setString(7, e.getCep());
            pstEnd.setString(8, e.getCidade());
            pstEnd.setString(9, e.getEstado());
            pstEnd.setString(10, e.getPais() != null ? e.getPais() : "Brasil");
            pstEnd.setString(11, e.getObservacoes());
            pstEnd.setString(12, e.getTipoEndereco());
            pstEnd.setString(13, e.getFraseIdentificacao());
            pstEnd.setBoolean(14, e.getPreferencial());
            pstEnd.setString(15, e.getComplemento());
            pstEnd.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Erro ao inserir endereço", ex);
        }
    }
    
    public void alterarEndereco(Endereco e) {
        try (Connection conn = Conexao.getConnection()) {
            String sqlEnd = "UPDATE enderecos SET tipo_residencia=?, tipo_logradouro=?, logradouro=?, numero=?, bairro=?, cep=?, cidade=?, estado=?, pais=?, observacoes=?, tipo_endereco=?, frase_identificacao=?, preferencial=?, complemento=? WHERE id=?";
            PreparedStatement pstEnd = conn.prepareStatement(sqlEnd);
            pstEnd.setString(1, e.getTipoResidencia());
            pstEnd.setString(2, e.getTipoLogradouro());
            pstEnd.setString(3, e.getLogradouro());
            pstEnd.setString(4, e.getNumero());
            pstEnd.setString(5, e.getBairro());
            pstEnd.setString(6, e.getCep());
            pstEnd.setString(7, e.getCidade());
            pstEnd.setString(8, e.getEstado());
            pstEnd.setString(9, e.getPais());
            pstEnd.setString(10, e.getObservacoes());
            pstEnd.setString(11, e.getTipoEndereco());
            pstEnd.setString(12, e.getFraseIdentificacao());
            pstEnd.setBoolean(13, e.getPreferencial());
            pstEnd.setString(14, e.getComplemento());
            pstEnd.setInt(15, e.getId());
            pstEnd.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Erro ao alterar endereço", ex);
        }
    }

    public void excluirEndereco(int idEndereco) {
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("DELETE FROM enderecos WHERE id = ?")) {
            pst.setInt(1, idEndereco);
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao excluir endereco", e);
        }
    }

    public void adicionarCartao(CartaoCredito c, int clienteId) {
        try (Connection conn = Conexao.getConnection()) {
            String sqlCartao = "INSERT INTO cartoes_credito (cliente_id, bandeira_id, numero, nome_impresso, validade, cvv, preferencial) "
                             + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement pstCar = conn.prepareStatement(sqlCartao);
            pstCar.setInt(1, clienteId);
            int bandeiraId = buscarBandeiraId(c.getBandeira().getNome(), conn);
            pstCar.setInt(2, bandeiraId);
            pstCar.setString(3, c.getNumero());
            pstCar.setString(4, c.getNomeImpresso());
            pstCar.setString(5, c.getValidade());
            pstCar.setString(6, c.getCvv());
            pstCar.setBoolean(7, c.getPreferencial());
            pstCar.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Erro ao adicionar cartão", ex);
        }
    }

    public void excluirCartao(int idCartao) {
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("DELETE FROM cartoes_credito WHERE id = ?")) {
            pst.setInt(1, idCartao);
            pst.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao excluir cartao", e);
        }
    }

    public void tornarEnderecoPrincipal(int idEndereco, int idCliente) {
        try (Connection conn = Conexao.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement pst1 = conn.prepareStatement("UPDATE enderecos SET preferencial = false WHERE cliente_id = ?");
                 PreparedStatement pst2 = conn.prepareStatement("UPDATE enderecos SET preferencial = true WHERE id = ?")) {
                pst1.setInt(1, idCliente);
                pst1.executeUpdate();
                pst2.setInt(1, idEndereco);
                pst2.executeUpdate();
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Erro ao tornar endereco principal", ex);
        }
    }

    public void tornarCartaoPrincipal(int idCartao, int idCliente) {
        try (Connection conn = Conexao.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement pst1 = conn.prepareStatement("UPDATE cartoes_credito SET preferencial = false WHERE cliente_id = ?");
                 PreparedStatement pst2 = conn.prepareStatement("UPDATE cartoes_credito SET preferencial = true WHERE id = ?")) {
                pst1.setInt(1, idCliente);
                pst1.executeUpdate();
                pst2.setInt(1, idCartao);
                pst2.executeUpdate();
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Erro ao tornar cartao principal", ex);
        }
    }
}
