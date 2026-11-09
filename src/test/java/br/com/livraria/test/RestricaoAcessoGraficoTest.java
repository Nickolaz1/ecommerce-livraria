package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(18)
public class RestricaoAcessoGraficoTest extends BaseTest {

    @Test
    public void testAcessoAoGraficoExclusivoDoAdministrador() throws InterruptedException {
        // 1. Acesso ao Dashboard administrativo - O link 'Dashboard' e o gráfico de análise DEVEM estar presentes
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2500);

        List<WebElement> linksAdmin = driver.findElements(By.linkText("Dashboard"));
        assertTrue(linksAdmin.size() > 0, "O link de Dashboard deve estar visível no menu do Administrador.");
        assertTrue(driver.findElement(By.className("page-title")).getText().contains("Painel Administrativo"), 
                "O Dashboard com análise de vendas deve estar acessível pelo Administrador.");
        assertTrue(driver.findElements(By.id("svgGraficoVendas")).size() > 0,
                "O gráfico de análise de vendas deve estar presente no Dashboard do Administrador.");

        // 2. Acesso à área do cliente - O menu administrativo NÃO deve estar na navegação do cliente
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(2000);

        WebElement navCliente = driver.findElement(By.className("nav"));
        assertFalse(navCliente.getText().contains("Dashboard"), 
                "O perfil cliente NÃO deve ter acesso ao menu de Dashboard gerencial.");

        // 3. Tentativa de acesso forçado como perfil cliente deve ser bloqueada (HTTP 403)
        driver.get("http://localhost:8080/admin/index?perfil=cliente");
        Thread.sleep(1500);
        assertTrue(driver.getPageSource().contains("Acesso negado"), 
                "O acesso direto ao gráfico por perfil cliente deve ser negado.");
    }
}
