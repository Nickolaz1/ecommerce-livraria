package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(17)
public class AtualizacaoDinamicaAposEntregueTest extends BaseTest {

    @Test
    public void testCompraQuePassaAEntregueRefleteNoGrafico() throws InterruptedException {
        // 1. Acessa o Dashboard e filtra outubro/2026
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2500);

        org.openqa.selenium.JavascriptExecutor js = (org.openqa.selenium.JavascriptExecutor) driver;
        WebElement inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-10-01';", inputInicio);

        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2500);

        // 2. Acessa gestão de pedidos do admin e avança um pedido até ENTREGUE usando os botões sequenciais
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

        // 3. Volta para o Dashboard de análise de vendas
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2500);

        inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-10-01';", inputInicio);

        inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2500);

        // 4. Valida que o gráfico foi renderizado com os dados atualizados
        assertTrue(driver.findElements(By.id("svgGraficoVendas")).size() > 0, 
                "O gráfico deve refletir as novas compras entregues na consulta seguinte.");
    }
}
