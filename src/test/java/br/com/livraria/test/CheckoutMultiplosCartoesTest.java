package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import static org.junit.jupiter.api.Assertions.assertTrue;
import java.util.List;

@Order(4)
public class CheckoutMultiplosCartoesTest extends BaseTest {

    @Test
    public void testCompraComMultiplosCartoes() throws InterruptedException {
        // 1. Acessa o catálogo e adiciona um livro
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000);

        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(4000);
        
        // Vai para o carrinho
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000);
        
        // Vai para o checkout
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(4000);
        
        // Na tela de checkout, pegamos as listas de campos de valor de cartão e os botões "Máx"
        List<WebElement> inputsValorCartao = driver.findElements(By.xpath("//input[starts-with(@name, 'valorCartao_')]"));
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        
        assertTrue(inputsValorCartao.size() >= 2, "O cliente precisa ter pelo menos 2 cartões cadastrados.");
        
        // 2. Preenche R$ 15,00 no primeiro cartão
        inputsValorCartao.get(0).sendKeys("15");
        Thread.sleep(4000); // Pausa para visualizarmos o valor de 15 sendo digitado
        
        // 3. Preenche o restante no segundo cartão usando o botão "Máx"
        botoesMax.get(1).click();
        Thread.sleep(4000); // Pausa para vermos o JavaScript calculando e preenchendo o restante
        
        // 4. Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(6000); // Pausa longa para aguardar o redirecionamento
        
        // 5. Valida se o redirecionamento ocorreu com sucesso
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/pedidos"), "Deveria ter redirecionado para a tela de pedidos.");
    }
}
