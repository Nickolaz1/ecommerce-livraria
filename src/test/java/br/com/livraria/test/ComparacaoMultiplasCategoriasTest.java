package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(13)
public class ComparacaoMultiplasCategoriasTest extends BaseTest {

    @Test
    public void testComparacaoMultiplasCategoriasNoPeriodo() throws InterruptedException {
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        // 1. Marca pelo menos duas categorias para comparação (RF0055)
        List<WebElement> checkboxes = driver.findElements(By.className("categoria-checkbox"));
        assertTrue(checkboxes.size() >= 2, "Devem existir pelo menos 2 categorias disponíveis.");

        if (!checkboxes.get(0).isSelected()) checkboxes.get(0).click();
        if (!checkboxes.get(1).isSelected()) checkboxes.get(1).click();
        Thread.sleep(1500);

        // 2. Filtra
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(3000);

        // 3. Valida a presença de múltiplas linhas no gráfico (polylines)
        List<WebElement> linhas = driver.findElements(By.tagName("polyline"));
        assertTrue(linhas.size() >= 2, "Devem ser renderizadas pelo menos 2 linhas distintas no gráfico para comparação.");

        // 4. Valida a presença de múltiplos itens na legenda
        WebElement legenda = driver.findElement(By.id("graficoLegendaContainer"));
        assertTrue(legenda.getText().length() > 0, "A legenda deve conter o nome das categorias comparadas.");
    }
}
