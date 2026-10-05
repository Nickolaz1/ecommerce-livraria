package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;
import static org.junit.jupiter.api.Assertions.assertTrue;
import java.util.List;

@Order(3)
public class CheckoutNovoEnderecoCartaoTest extends BaseTest {

    @Test
    public void testCompraComNovoEnderecoENovoCartao() throws InterruptedException {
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
        
        // -------------------------------------------------------------
        // 2. INSERIR NOVO CARTÃO
        // -------------------------------------------------------------
        driver.findElement(By.xpath("//button[contains(text(), '+ Adicionar Novo Cartão')]")).click();
        Thread.sleep(3000); // Aguarda o modal abrir visualmente
        
        new Select(driver.findElement(By.name("cartao_bandeira"))).selectByVisibleText("Visa");
        driver.findElement(By.name("cartao_numero")).sendKeys("1111222233334444");
        driver.findElement(By.name("cartao_titular")).sendKeys("AUTOMACAO TESTE");
        driver.findElement(By.name("cartao_validade")).sendKeys("12/30");
        driver.findElement(By.name("cartao_cvv")).sendKeys("123");
        
        Thread.sleep(2000); // Pausa visual
        driver.findElement(By.xpath("//button[text()='Salvar Cartão']")).click();
        Thread.sleep(5000); // Aguarda a página recarregar
        
        // -------------------------------------------------------------
        // 3. INSERIR NOVO ENDEREÇO (NORDESTE - BA)
        // -------------------------------------------------------------
        driver.findElement(By.xpath("//button[contains(text(), '+ Inserir Novo Endereço')]")).click();
        Thread.sleep(3000); // Aguarda o modal abrir
        
        driver.findElement(By.name("cep")).sendKeys("40010-000", org.openqa.selenium.Keys.TAB);
        Thread.sleep(4000); // Aguarda o ViaCEP resolver e preencher os campos automaticamente
        
        driver.findElement(By.name("frase_identificacao")).sendKeys("Endereco Nordeste Auto");
        new Select(driver.findElement(By.name("tipo_endereco"))).selectByValue("Entrega");
        driver.findElement(By.name("numero")).sendKeys("123");
        new Select(driver.findElement(By.name("tipo_residencia"))).selectByValue("Casa");
        
        Thread.sleep(2000); // Pausa para ver preenchimento
        driver.findElement(By.xpath("//form[@id='formEnd']//button[text()='Salvar Endereço']")).click();
        Thread.sleep(5000); // Aguarda a página recarregar
        
        // -------------------------------------------------------------
        // 4. INSERIR NOVO ENDEREÇO (SUL - RS)
        // -------------------------------------------------------------
        driver.findElement(By.xpath("//button[contains(text(), '+ Inserir Novo Endereço')]")).click();
        Thread.sleep(3000); // Aguarda o modal abrir
        
        driver.findElement(By.name("cep")).sendKeys("90010-000", org.openqa.selenium.Keys.TAB);
        Thread.sleep(4000); // Aguarda o ViaCEP resolver e preencher os campos automaticamente
        
        driver.findElement(By.name("frase_identificacao")).sendKeys("Endereco Sul Auto");
        new Select(driver.findElement(By.name("tipo_endereco"))).selectByValue("Entrega");
        driver.findElement(By.name("numero")).sendKeys("456");
        new Select(driver.findElement(By.name("tipo_residencia"))).selectByValue("Apartamento");
        
        Thread.sleep(2000); // Pausa para ver preenchimento
        driver.findElement(By.xpath("//form[@id='formEnd']//button[text()='Salvar Endereço']")).click();
        Thread.sleep(5000); // Aguarda a página recarregar
        
        // -------------------------------------------------------------
        // 5. DANÇA DO FRETE DINÂMICO
        // -------------------------------------------------------------
        // Por padrão o endereço de SP (Sudeste) já deve estar selecionado ou na tela. Vamos clicar nele para garantir o frete base.
        List<WebElement> radiosSP = driver.findElements(By.xpath("//input[@name='enderecoId' and @data-estado='SP']"));
        if(!radiosSP.isEmpty()) {
            radiosSP.get(0).click();
            Thread.sleep(4000); // Aguarda a visualização do frete Sudeste
        }
        
        // Seleciona o endereço do Sul (RS)
        List<WebElement> radiosRS = driver.findElements(By.xpath("//input[@name='enderecoId' and @data-estado='RS']"));
        if(!radiosRS.isEmpty()) {
            radiosRS.get(radiosRS.size() - 1).click(); // Pega o recém criado
            Thread.sleep(4000); // Aguarda a visualização do frete Sul
        }
        
        // Seleciona o endereço do Nordeste (BA) - Este será o endereço final da compra
        List<WebElement> radiosBA = driver.findElements(By.xpath("//input[@name='enderecoId' and @data-estado='BA']"));
        if(!radiosBA.isEmpty()) {
            radiosBA.get(radiosBA.size() - 1).click(); // Pega o recém criado
            Thread.sleep(4000); // Aguarda a visualização do frete Nordeste
        }
        
        // -------------------------------------------------------------
        // 6. PREENCHER VALOR NO CARTÃO E CONFIRMAR A COMPRA
        // -------------------------------------------------------------
        // Clica no botão "Máx" do ÚLTIMO cartão cadastrado (que tem o total somado com o frete do Nordeste)
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        assertTrue(botoesMax.size() > 0, "Deveria haver cartões cadastrados.");
        botoesMax.get(botoesMax.size() - 1).click();
        Thread.sleep(4000); // Pausa visual
        
        // Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(6000); // Pausa longa para processamento
        
        // Valida redirecionamento final
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/pedidos"), "Deveria ter redirecionado para a tela de pedidos.");
    }
}
