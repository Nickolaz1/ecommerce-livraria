package br.com.livraria.dominio;

public class Endereco extends EntidadeDominio {
    private String fraseIdentificacao; // Nome/Frase curta (ex: "Casa da Praia")
    private String tipoResidencia; // Casa, Apartamento, etc
    private String tipoLogradouro; // Rua, Av., etc
    private String logradouro;
    private String numero;
    private String complemento;
    private String bairro;
    private String cep;
    private String cidade;
    private String estado;
    private String pais = "Brasil";
    private String observacoes;
    private String tipoEndereco; // Entrega, Cobrança, Residencial
    private Boolean preferencial = false;

    // Getters and Setters
    public String getFraseIdentificacao() { return fraseIdentificacao; }
    public void setFraseIdentificacao(String fraseIdentificacao) { this.fraseIdentificacao = fraseIdentificacao; }

    public String getTipoResidencia() { return tipoResidencia; }
    public void setTipoResidencia(String tipoResidencia) { this.tipoResidencia = tipoResidencia; }

    public String getTipoLogradouro() { return tipoLogradouro; }
    public void setTipoLogradouro(String tipoLogradouro) { this.tipoLogradouro = tipoLogradouro; }

    public String getLogradouro() { return logradouro; }
    public void setLogradouro(String logradouro) { this.logradouro = logradouro; }

    public String getNumero() { return numero; }
    public void setNumero(String numero) { this.numero = numero; }

    public String getComplemento() { return complemento; }
    public void setComplemento(String complemento) { this.complemento = complemento; }

    public String getBairro() { return bairro; }
    public void setBairro(String bairro) { this.bairro = bairro; }

    public String getCep() { return cep; }
    public void setCep(String cep) { this.cep = cep; }

    public String getCidade() { return cidade; }
    public void setCidade(String cidade) { this.cidade = cidade; }

    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }

    public String getPais() { return pais; }
    public void setPais(String pais) { this.pais = pais; }

    public String getObservacoes() { return observacoes; }
    public void setObservacoes(String observacoes) { this.observacoes = observacoes; }

    public String getTipoEndereco() { return tipoEndereco; }
    public void setTipoEndereco(String tipoEndereco) { this.tipoEndereco = tipoEndereco; }

    public Boolean getPreferencial() { return preferencial; }
    public void setPreferencial(Boolean preferencial) { this.preferencial = preferencial; }
}
