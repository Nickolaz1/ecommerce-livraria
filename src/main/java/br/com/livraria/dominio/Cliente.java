package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class Cliente extends EntidadeDominio {
    private String nome;
    private String genero;
    private Date dataNascimento;
    private String cpf;
    private String tipoTelefone;
    private String ddd;
    private String numeroTelefone;
    private String email;
    private String senha;
    private Integer ranking = 0;
    private Boolean ativo = true;

    private List<Endereco> enderecos = new ArrayList<>();
    private List<CartaoCredito> cartoes = new ArrayList<>();

    // Getters and Setters
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }

    public String getGenero() { return genero; }
    public void setGenero(String genero) { this.genero = genero; }

    public Date getDataNascimento() { return dataNascimento; }
    public void setDataNascimento(Date dataNascimento) { this.dataNascimento = dataNascimento; }

    public String getCpf() { return cpf; }
    public void setCpf(String cpf) { this.cpf = cpf; }

    public String getTipoTelefone() { return tipoTelefone; }
    public void setTipoTelefone(String tipoTelefone) { this.tipoTelefone = tipoTelefone; }

    public String getDdd() { return ddd; }
    public void setDdd(String ddd) { this.ddd = ddd; }

    public String getNumeroTelefone() { return numeroTelefone; }
    public void setNumeroTelefone(String numeroTelefone) { this.numeroTelefone = numeroTelefone; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getSenha() { return senha; }
    public void setSenha(String senha) { this.senha = senha; }

    public Integer getRanking() { return ranking; }
    public void setRanking(Integer ranking) { this.ranking = ranking; }

    public Boolean getAtivo() { return ativo; }
    public void setAtivo(Boolean ativo) { this.ativo = ativo; }

    public List<Endereco> getEnderecos() { return enderecos; }
    public void setEnderecos(List<Endereco> enderecos) { this.enderecos = enderecos; }

    public List<CartaoCredito> getCartoes() { return cartoes; }
    public void setCartoes(List<CartaoCredito> cartoes) { this.cartoes = cartoes; }

    public String getCpfFormatado() {
        if (cpf != null && cpf.length() == 11) {
            return cpf.substring(0, 3) + "." + cpf.substring(3, 6) + "." + cpf.substring(6, 9) + "-" + cpf.substring(9, 11);
        }
        return cpf;
    }
}
