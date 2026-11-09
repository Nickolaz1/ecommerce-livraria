package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(12)
public class ConsultaCategoriaValoresEntregueTest extends BaseTest {

    @Test
    public void testConsultaCategoriaValoresEntregue() throws InterruptedException {
        // 1. Acessa a tela de Análise de Vendas do Administrador
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        // 2. Define o período de 2026-05-01 até 2026-10-31
        org.openqa.selenium.JavascriptExecutor js = (org.openqa.selenium.JavascriptExecutor) driver;
        WebElement inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-05-01';", inputInicio);

        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);

        // 3. Deixa selecionada apenas uma categoria (ex: Fantasia ou Tecnologia)
        List<WebElement> checkboxes = driver.findElements(By.className("categoria-checkbox"));
        for (int i = 1; i < checkboxes.size(); i++) {
            if (checkboxes.get(i).isSelected()) {
                checkboxes.get(i).click();
            }
        }
        Thread.sleep(1500);

        // 4. Clica em Filtrar / Comparar
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(3000);

        // 5. Valida que o gráfico SVG foi gerado e contém pontos com valores em R$
        assertTrue(driver.findElements(By.id("svgGraficoVendas")).size() > 0, "O gráfico SVG deve ser renderizado.");
        List<WebElement> pontos = driver.findElements(By.className("dot-point"));
        assertTrue(pontos.size() > 0, "Devem ser exibidos os pontos mensais da categoria no gráfico.");

        // Valida que os valores formatados em R$ estão presentes nos dados do ponto
        String valorPonto = pontos.get(0).getAttribute("data-valor");
        assertTrue(valorPonto.contains("R$"), "Os valores devem estar formatados em padrão monetário (R$).");
    }
}
