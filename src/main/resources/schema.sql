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

INSERT IGNORE INTO bandeiras (nome) VALUES ('Visa'), ('Mastercard'), ('American Express'), ('Elo'), ('Hipercard');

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
