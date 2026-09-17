package br.com.livraria.dominio;

public class CartaoCredito extends EntidadeDominio {
    private Bandeira bandeira;
    private String numero;
    private String nomeImpresso;
    private String validade;
    private String cvv;
    private Boolean preferencial = false;

    public Bandeira getBandeira() { return bandeira; }
    public void setBandeira(Bandeira bandeira) { this.bandeira = bandeira; }

    public String getNumero() { return numero; }
    public void setNumero(String numero) { this.numero = numero; }

    public String getNomeImpresso() { return nomeImpresso; }
    public void setNomeImpresso(String nomeImpresso) { this.nomeImpresso = nomeImpresso; }

    public String getValidade() { return validade; }
    public void setValidade(String validade) { this.validade = validade; }

    public String getCvv() { return cvv; }
    public void setCvv(String cvv) { this.cvv = cvv; }

    public Boolean getPreferencial() { return preferencial; }
    public void setPreferencial(Boolean preferencial) { this.preferencial = preferencial; }
}
