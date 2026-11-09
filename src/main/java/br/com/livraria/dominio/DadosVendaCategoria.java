package br.com.livraria.dominio;

import java.math.BigDecimal;

public class DadosVendaCategoria {
    private Integer categoriaId;
    private String categoriaNome;
    private String periodo; // "2026-05"
    private BigDecimal totalVendas;

    public DadosVendaCategoria() {}

    public DadosVendaCategoria(Integer categoriaId, String categoriaNome, String periodo, BigDecimal totalVendas) {
        this.categoriaId = categoriaId;
        this.categoriaNome = categoriaNome;
        this.periodo = periodo;
        this.totalVendas = totalVendas;
    }

    public Integer getCategoriaId() { return categoriaId; }
    public void setCategoriaId(Integer categoriaId) { this.categoriaId = categoriaId; }

    public String getCategoriaNome() { return categoriaNome; }
    public void setCategoriaNome(String categoriaNome) { this.categoriaNome = categoriaNome; }

    public String getPeriodo() { return periodo; }
    public void setPeriodo(String periodo) { this.periodo = periodo; }

    public BigDecimal getTotalVendas() { return totalVendas; }
    public void setTotalVendas(BigDecimal totalVendas) { this.totalVendas = totalVendas; }
}
