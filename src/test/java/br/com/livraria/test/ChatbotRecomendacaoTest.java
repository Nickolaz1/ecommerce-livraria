package br.com.livraria.test;

import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestMethodOrder;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class ChatbotRecomendacaoTest extends BaseTest {

    private static final String BASE_URL = "http://localhost:8080";

    @Test
    @Order(1)
    public void testTrocaClienteAtivoEPreferenciasNaMinhaConta() {
        WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(15));

        driver.get(BASE_URL + "/cliente/conta");
        WebElement selectEl = wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("selectClienteAtivo")));
        Select selectCliente = new Select(selectEl);

        // Seleciona Lucas Mendes (#14)
        selectCliente.selectByValue("14");
        wait.until(ExpectedConditions.urlContains("trocaCliente=ok"));

        WebElement nomeInput = driver.findElement(By.name("nome"));
        assertEquals("Lucas Mendes", nomeInput.getAttribute("value"), "Os dados da Minha Conta devem refletir Lucas Mendes.");

        // Verifica que Meus Pedidos também reflete Lucas Mendes
        driver.get(BASE_URL + "/cliente/pedidos");
        String pedidosLucas = driver.getPageSource();
        assertTrue(pedidosLucas.contains("Fundação") || pedidosLucas.contains("Clean Code"),
                "Os pedidos de Lucas Mendes devem aparecer em Meus Pedidos.");

        // Edita e salva preferências literárias de Lucas
        driver.get(BASE_URL + "/cliente/conta");
        WebElement estiloInput = wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("estiloLeitura")));
        estiloInput.clear();
        estiloInput.sendKeys("Técnico, reflexivo e futurista");
        driver.findElement(By.id("btnSalvarPreferencias")).click();
        wait.until(ExpectedConditions.urlContains("prefSalva=ok"));
        assertTrue(driver.getPageSource().contains("Preferências salvas com sucesso"));

        // Troca para Mariana Costa (#15)
        Select selectCliente2 = new Select(driver.findElement(By.id("selectClienteAtivo")));
        selectCliente2.selectByValue("15");
        wait.until(ExpectedConditions.urlContains("trocaCliente=ok"));
        assertEquals("Mariana Costa", driver.findElement(By.name("nome")).getAttribute("value"),
                "Os dados da Minha Conta devem refletir Mariana Costa após a troca.");
    }

    @Test
    @Order(2)
    public void testChatbotRecomendacoesDistintasEFeedbackPersistido() {
        WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(120));

        // 1. Seleciona Lucas Mendes (#14 - Sci-Fi, Distopia, Tecnologia)
        driver.get(BASE_URL + "/cliente/conta");
        new Select(wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("selectClienteAtivo")))).selectByValue("14");
        wait.until(ExpectedConditions.urlContains("trocaCliente=ok"));

        // 2. Abre o Chatbot pelo botão flutuante do Catálogo
        driver.get(BASE_URL + "/cliente/catalogo");
        wait.until(ExpectedConditions.elementToBeClickable(By.cssSelector("a.chat-fab"))).click();
        assertEquals("Lucas Mendes", wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("saudacaoClienteNome"))).getText());

        int qtdAntesLucas = driver.findElements(By.cssSelector(".msg.bot-msg")).size();
        WebElement input = wait.until(ExpectedConditions.elementToBeClickable(By.id("chatInput")));
        input.sendKeys("Quais livros você recomenda para mim com base no meu histórico de compras e preferências?");
        driver.findElement(By.id("btnEnviarChat")).click();

        // Aguarda resposta real do Ollama
        wait.until(ExpectedConditions.invisibilityOfElementLocated(By.id("chatLoading")));
        List<WebElement> msgsLucas = wait.until(ExpectedConditions.numberOfElementsToBeMoreThan(By.cssSelector(".msg.bot-msg"), qtdAntesLucas));
        WebElement ultimaRespLucas = msgsLucas.get(msgsLucas.size() - 1);
        String textoLucas = ultimaRespLucas.findElement(By.className("bot-text")).getText();
        assertFalse(textoLucas.trim().isEmpty(), "O chatbot deve responder com texto personalizado para Lucas.");

        // 3. Avalia a resposta como ÚTIL e valida persistência após reload
        String msgId = ultimaRespLucas.getAttribute("data-msg-id");
        WebElement btnUtil = ultimaRespLucas.findElement(By.cssSelector(".btn-fb-util"));
        btnUtil.click();
        wait.until(ExpectedConditions.attributeContains(btnUtil, "class", "ativo-util"));

        driver.navigate().refresh();
        WebElement btnUtilAposReload = wait.until(ExpectedConditions.visibilityOfElementLocated(
                By.cssSelector(".btn-fb-util[data-msg-id='" + msgId + "']")));
        assertTrue(btnUtilAposReload.getAttribute("class").contains("ativo-util"),
                "A avaliação Útil deve permanecer persistida após recarregar a página.");

        // 4. Troca para Mariana Costa (#15 - Fantasia, Romance, Suspense)
        driver.get(BASE_URL + "/cliente/conta");
        new Select(wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("selectClienteAtivo")))).selectByValue("15");
        wait.until(ExpectedConditions.urlContains("trocaCliente=ok"));

        driver.get(BASE_URL + "/cliente/catalogo");
        wait.until(ExpectedConditions.elementToBeClickable(By.cssSelector("a.chat-fab"))).click();
        assertEquals("Mariana Costa", wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("saudacaoClienteNome"))).getText());

        int qtdAntesMariana = driver.findElements(By.cssSelector(".msg.bot-msg")).size();
        WebElement inputMariana = wait.until(ExpectedConditions.elementToBeClickable(By.id("chatInput")));
        inputMariana.sendKeys("Quais livros você recomenda para mim com base no meu histórico de compras e preferências?");
        driver.findElement(By.id("btnEnviarChat")).click();

        wait.until(ExpectedConditions.invisibilityOfElementLocated(By.id("chatLoading")));
        List<WebElement> msgsMariana = wait.until(ExpectedConditions.numberOfElementsToBeMoreThan(By.cssSelector(".msg.bot-msg"), qtdAntesMariana));
        String textoMariana = msgsMariana.get(msgsMariana.size() - 1).findElement(By.className("bot-text")).getText();
        assertFalse(textoMariana.trim().isEmpty(), "O chatbot deve responder com texto personalizado para Mariana.");
        assertNotEquals(textoLucas, textoMariana, "Clientes com históricos distintos devem receber recomendações distintas.");

        // 5. Valida painel Admin IA & Treinamento (/admin/ia)
        driver.get(BASE_URL + "/admin/ia");
        WebElement kpiExemplos = wait.until(ExpectedConditions.visibilityOfElementLocated(By.id("kpiTotalExemplos")));
        assertTrue(Integer.parseInt(kpiExemplos.getText().trim()) > 20, "Dataset JSONL deve conter massa de treinamento.");
        assertTrue(driver.findElement(By.id("tabelaFeedbacks")).getText().contains("Lucas Mendes"),
                "O feedback recém-registrado por Lucas Mendes deve aparecer no painel Admin de IA.");
        assertTrue(driver.findElement(By.id("btnExportarDataset")).isDisplayed(),
                "O botão de exportação do dataset JSONL deve estar disponível.");
    }
}
