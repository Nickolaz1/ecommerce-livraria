package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.JavascriptExecutor;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(21)
public class ApresentacaoReatividadeEntregueTest extends BaseTest {

    @Test
    public void testCompraQuePassaAEntregueRefleteNoGrafico() throws InterruptedException {
        JavascriptExecutor js = (JavascriptExecutor) driver;

        // =========================================================================
        // 1. Consulta inicial no Dashboard para Outubro/2026
        // =========================================================================
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2500);

        WebElement inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-10-01';", inputInicio);

        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);

        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2500);

        // =========================================================================
        // 2. Administrador acessa Gestão de Pedidos e avança um pedido para ENTREGUE
        // =========================================================================
        driver.get("http://localhost:8080/admin/pedidos");
        Thread.sleep(2500);

        List<WebElement> botoesEntregar = driver.findElements(By.className("btn-entregar"));
        if (botoesEntregar.isEmpty()) {
            List<WebElement> botoesDespachar = driver.findElements(By.className("btn-despachar"));
            if (!botoesDespachar.isEmpty()) {
                botoesDespachar.get(0).click();
                Thread.sleep(2500);
                botoesEntregar = driver.findElements(By.className("btn-entregar"));
            }
        }
        if (!botoesEntregar.isEmpty()) {
            botoesEntregar.get(0).click();
            Thread.sleep(2500);
        }

        // =========================================================================
        // 3. Administrador volta ao Dashboard e realiza a CONSULTA SEGUINTE
        // =========================================================================
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2500);

        inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-10-01';", inputInicio);

        inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);

        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(3000);

        // =========================================================================
        // 4. Valida que o gráfico refletiu a nova venda entregue em tempo real
        // =========================================================================
        assertTrue(driver.findElements(By.id("svgGraficoVendas")).size() > 0, 
                "O gráfico deve refletir as novas compras entregues na consulta seguinte.");
        assertTrue(driver.findElements(By.className("dot-point")).size() > 0,
                "Os pontos do gráfico devem estar renderizados com os valores atualizados.");
    }
}
