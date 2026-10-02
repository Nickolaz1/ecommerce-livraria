package br.com.livraria.dominio;
public class Fornecedor extends EntidadeDominio {
    private String nome;
    public Fornecedor() {}
    public Fornecedor(Integer id, String nome) { this.setId(id); this.nome = nome; }
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
}