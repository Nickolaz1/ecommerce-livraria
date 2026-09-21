CREATE DATABASE IF NOT EXISTS livraria;
USE livraria;

CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    genero VARCHAR(50),
    data_nascimento DATE NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    tipo_telefone VARCHAR(20) NOT NULL,
    ddd VARCHAR(3) NOT NULL,
    numero_telefone VARCHAR(15) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    ranking INT DEFAULT 0,
    ativo BOOLEAN DEFAULT TRUE,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE enderecos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    tipo_residencia VARCHAR(50),
    tipo_logradouro VARCHAR(50),
    logradouro VARCHAR(255) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    complemento VARCHAR(100),
    bairro VARCHAR(100) NOT NULL,
    cep VARCHAR(20) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado VARCHAR(50) NOT NULL,
    pais VARCHAR(50) DEFAULT 'Brasil',
    observacoes TEXT,
    tipo_endereco VARCHAR(50) NOT NULL,
    frase_identificacao VARCHAR(100),
    preferencial BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE CASCADE
);

CREATE TABLE bandeiras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE cartoes_credito (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    bandeira_id INT NOT NULL,
    numero VARCHAR(20) NOT NULL,
    nome_impresso VARCHAR(255) NOT NULL,
    validade VARCHAR(7) NOT NULL,
    cvv VARCHAR(4) NOT NULL,
    preferencial BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE CASCADE,
    FOREIGN KEY (bandeira_id) REFERENCES bandeiras(id)
);

INSERT INTO `bandeiras` (`id`, `nome`) VALUES (3,'Amex'),(4,'Elo'),(5,'Hipercard'),(2,'Mastercard'),(1,'Visa');
INSERT INTO `clientes` (`id`, `nome`, `genero`, `data_nascimento`, `cpf`, `tipo_telefone`, `ddd`, `numero_telefone`, `email`, `senha`, `ranking`, `ativo`, `data_cadastro`) VALUES (1,'Raul Carlos','Masculino','2019-01-08','04014415040','Fixo','11','92254789','raulcarlos@teste.com.br','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',1,1,'2026-09-18 18:36:58'),(2,'William Shakespeare','Masculino','2026-09-18','54125478965','Celular','011','964587454','will@teste.com','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',3,1,'2026-09-18 22:02:08'),(5,'Talita Souza','Feminino','2026-09-16','01541215465','Celular','11','985654121','talita@teste.com','5261af522892402a6834fdfd66463b2cb697f5e16b756ed63c8696681de8cf17',2,1,'2026-09-20 01:21:31'),(9,'João da Silva','Masculino','1990-05-15','11111111111','Celular','11','999990001','joao.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',2,1,'2026-09-21 18:11:58'),(10,'Maria Fernanda Souza','Feminino','1985-10-20','22222222222','Celular','21','999990002','maria.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),(11,'Carlos Costa Silva','Masculino','1995-02-28','33333333333','Celular','31','999990003','carlos.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),(12,'Ana Beatriz Lima','Feminino','1992-08-10','44444444444','Celular','41','999990004','ana.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',1,1,'2026-09-21 18:11:58'),(13,'Pedro Henrique Alves','Masculino','1988-12-05','55555555555','Celular','51','999990005','pedro.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',3,1,'2026-09-21 18:11:58');
INSERT INTO `enderecos` (`id`, `cliente_id`, `tipo_residencia`, `tipo_logradouro`, `logradouro`, `numero`, `complemento`, `bairro`, `cep`, `cidade`, `estado`, `pais`, `observacoes`, `tipo_endereco`, `frase_identificacao`, `preferencial`) VALUES (1,1,'Casa','Rua','Registro Velho','15','','Jardim Bartira','08151520','São Paulo','SP','Brasil','','Ambos','Casa',0),(2,2,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),(3,1,'Casa','Rua','Rua Ilha de Amboino','10','A','Jardim Soares','08460060','São Paulo','sp','Brasil',NULL,'Entrega','Casa',1),(4,1,'Casa','Rua','Ilha de Amboino','255','','Jardim Soares','08460060','São Paulo','SP','Brasil',NULL,'Entrega','casa do vizinho',0),(5,2,'Casa','Rua','Ilha de Amboino','15','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),(6,2,'Casa','Avenida','Teóphilo Salustiano','215','A','Vila Mogilar','08773080','Mogi das Cruzes','SP','Brasil','Somente entrega','Entrega','Trabalho',0),(8,2,'Casa','Rua','Rua Registro Velho','1','A','Jardim Bartira','08460380','São Paulo','RS','Brasil','','Ambos','casa na praia',1),(9,2,'Casa','Rua','Ilha de Amboino','250','','Jardim Soares','08460060','São Paulo','SP','Brasil','endereço de teste','Entrega','casa 2',0),(10,5,'Casa','Rua','Ilha de Amboino','56','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),(11,5,'Casa','Rua','Fernando Malo','15','','Jardim Soares','08460380','São Paulo','SP','Brasil','','Ambos','casa do vizinho',1),(14,9,'Casa','Rua','das Flores','123','','Centro','01000000','São Paulo','SP','Brasil','Casa verde','Ambos','Minha Casa',1),(15,10,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),(16,11,'Casa','Rua','da Paz','45','','Savassi','30110000','Belo Horizonte','MG','Brasil','','Entrega','Trabalho',1),(17,11,'Apartamento','Rua','Mato Grosso','200','Apto 10','Barro Preto','30180000','Belo Horizonte','MG','Brasil','','Cobrança','Casa dos Pais',0),(18,12,'Casa','Travessa','do Sol','99','','Batel','80420000','Curitiba','PR','Brasil','','Ambos','Casa',1),(20,13,'Casa','Rua','Ilha de Amboino','500','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Entrega','Casa dos pais',1),(21,13,'Apartamento','Rua','Fernando Malo','45','Bloco B','Jardim Soares','08460380','São Paulo','SP','Brasil','','Cobrança','Casa nova',0);
INSERT INTO `cartoes_credito` (`id`, `cliente_id`, `bandeira_id`, `numero`, `nome_impresso`, `validade`, `cvv`, `preferencial`) VALUES (1,1,3,'1111111111111111','raul carlos','1225','123',0),(2,1,1,'1245456985471452','raul carlos','1231','514',0),(3,1,2,'4512451789562154','raul carlos','1235','123',1),(4,2,5,'5487965874541214','will shake','1228','123',0),(5,2,4,'9854784578456232','will shake','1236','854',0),(6,2,5,'4154784521458745','will shake','1254','123',0),(7,2,4,'5412145478451254','will shake','1232','541',1),(8,5,3,'1234564454545454','Talita souza','1256','456',1),(11,9,1,'1111222233334444','JOAO DA SILVA','12/30','123',1),(12,10,2,'5555666677778888','MARIA F SOUZA','10/28','456',1),(13,11,1,'9999000011112222','CARLOS E COSTA','05/29','789',1),(14,12,3,'3333444455556666','ANA B LIMA','08/27','321',1),(15,13,2,'7777888899990000','PEDRO H ALVES','11/31','654',0),(16,13,1,'5412457898563254','não informado','1235','356',1);
