package br.com.livraria.dominio;
public class GrupoPrecificacao extends EntidadeDominio {
    private String nome;
    private Double margemLucro;
    public GrupoPrecificacao() {}
    public GrupoPrecificacao(Integer id, String nome, Double margemLucro) { this.setId(id); this.nome = nome; this.margemLucro = margemLucro; }
    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }
    public Double getMargemLucro() { return margemLucro; }
    public void setMargemLucro(Double margemLucro) { this.margemLucro = margemLucro; }
}