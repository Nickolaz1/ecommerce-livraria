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
            String sqlCliente = "INSERT INTO clientes (nome, genero, data_nascimento, cpf, telefone, email, senha, ranking, ativo) "
                              + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pst = conn.prepareStatement(sqlCliente, Statement.RETURN_GENERATED_KEYS);
            pst.setString(1, cliente.getNome());
            pst.setString(2, cliente.getGenero());
            pst.setDate(3, new java.sql.Date(cliente.getDataNascimento().getTime()));
            pst.setString(4, cliente.getCpf());
            pst.setString(5, cliente.getTelefone());
            pst.setString(6, cliente.getEmail());
            pst.setString(7, SenhaUtil.hashSenha(cliente.getSenha()));
            pst.setInt(8, cliente.getRanking());
            pst.setBoolean(9, cliente.getAtivo());

            pst.executeUpdate();

            ResultSet rs = pst.getGeneratedKeys();
            int clienteId = 0;
            if (rs.next()) {
                clienteId = rs.getInt(1);
                cliente.setId(clienteId);
            }

            // Inserir Endereços
            String sqlEndereco = "INSERT INTO enderecos (cliente_id, tipo_residencia, tipo_logradouro, logradouro, numero, complemento, bairro, cep, cidade, estado, pais, observacoes, tipo_endereco, preferencial) "
                               + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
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
                pstEnd.setString(11, e.getPais());
                pstEnd.setString(12, e.getObservacoes());
                pstEnd.setString(13, e.getTipoEndereco());
                pstEnd.setBoolean(14, e.getPreferencial());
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
            throw new RuntimeException("Erro ao salvar cliente", e);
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
        // Implementar a alteração do cliente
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
        try (Connection conn = Conexao.getConnection();
             PreparedStatement pst = conn.prepareStatement("SELECT * FROM clientes");
             ResultSet rs = pst.executeQuery()) {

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
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao consultar clientes", e);
        }
        return clientes;
    }
}
