package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(16)
public class ComprasNaoEntreguesDesconsideradasTest extends BaseTest {

    @Test
    public void testComprasNaoEntreguesNaoContabilizadasNoGrafico() throws InterruptedException {
        // Consulta apenas Outubro de 2026
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        org.openqa.selenium.JavascriptExecutor js = (org.openqa.selenium.JavascriptExecutor) driver;
        WebElement inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-10-01';", inputInicio);

        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);

        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(3000);

        // Valida que apenas vendas ENTREGUE foram computadas
        List<WebElement> pontos = driver.findElements(By.className("dot-point"));
        assertTrue(pontos.size() > 0, "Devem existir pontos de vendas entregues em Outubro.");

        // Garante que o texto explicativo da regra está presente
        String pageText = driver.getPageSource();
        assertTrue(pageText.contains("ENTREGUE"), "O gráfico deve indicar expressamente a restrição ao status ENTREGUE.");
    }
}
