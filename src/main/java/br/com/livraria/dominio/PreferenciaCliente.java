package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class PreferenciaCliente extends EntidadeDominio {
    private Integer clienteId;
    private String autoresFavoritos;
    private String temasInteresse;
    private String estiloLeitura;
    private Date dataAtualizacao;
    private List<Categoria> categoriasFavoritas = new ArrayList<>();

    public Integer getClienteId() { return clienteId; }
    public void setClienteId(Integer clienteId) { this.clienteId = clienteId; }

    public String getAutoresFavoritos() { return autoresFavoritos; }
    public void setAutoresFavoritos(String autoresFavoritos) { this.autoresFavoritos = autoresFavoritos; }

    public String getTemasInteresse() { return temasInteresse; }
    public void setTemasInteresse(String temasInteresse) { this.temasInteresse = temasInteresse; }

    public String getEstiloLeitura() { return estiloLeitura; }
    public void setEstiloLeitura(String estiloLeitura) { this.estiloLeitura = estiloLeitura; }

    public Date getDataAtualizacao() { return dataAtualizacao; }
    public void setDataAtualizacao(Date dataAtualizacao) { this.dataAtualizacao = dataAtualizacao; }

    public List<Categoria> getCategoriasFavoritas() { return categoriasFavoritas; }
    public void setCategoriasFavoritas(List<Categoria> categoriasFavoritas) { this.categoriasFavoritas = categoriasFavoritas; }

    public boolean possuiCategoria(Integer categoriaId) {
        if (categoriaId == null || categoriasFavoritas == null) return false;
        for (Categoria c : categoriasFavoritas) {
            if (categoriaId.equals(c.getId())) {
                return true;
            }
        }
        return false;
    }
}
