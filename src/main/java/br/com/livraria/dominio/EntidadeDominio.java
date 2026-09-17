package br.com.livraria.dominio;

import java.util.Date;

public abstract class EntidadeDominio {
    private Integer id;
    private Date dataCadastro;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    
    public Date getDataCadastro() { return dataCadastro; }
    public void setDataCadastro(Date dataCadastro) { this.dataCadastro = dataCadastro; }
}
