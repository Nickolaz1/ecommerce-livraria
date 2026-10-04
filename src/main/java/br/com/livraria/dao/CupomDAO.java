package br.com.livraria.dao;

import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.util.Conexao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CupomDAO implements IDAO {

    @Override
    public void salvar(EntidadeDominio entidade) {}

    @Override
    public void alterar(EntidadeDominio entidade) {}

    @Override
    public void excluir(EntidadeDominio entidade) {}

    @Override
    public List<EntidadeDominio> consultar(EntidadeDominio entidade) {
        List<EntidadeDominio> cupons = new ArrayList<>();
        String sql = "SELECT * FROM cupons";

        try (Connection conn = Conexao.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Cupom c = new Cupom();
                    c.setId(rs.getInt("id"));
                    c.setCodigo(rs.getString("codigo"));
                    c.setTipo(rs.getString("tipo"));
                    c.setTipoDesconto(rs.getString("tipo_desconto"));
                    c.setValor(rs.getDouble("valor"));
                    c.setValidade(rs.getDate("validade"));
                    c.setUsado(rs.getBoolean("usado"));
                    cupons.add(c);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        System.out.println("Buscando cupons -> Retornou " + cupons.size()); return cupons;
    }
}