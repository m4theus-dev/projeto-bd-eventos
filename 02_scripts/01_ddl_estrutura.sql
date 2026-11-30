CREATE DATABASE projeto_bd_eventos;

USE projeto_bd_eventos;

-- DDL
CREATE TABLE organizadores(
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE locais(
    id_local INT AUTO_INCREMENT PRIMARY KEY,
    endereco VARCHAR(150) NOT NULL,
    limite_publico INT NOT NULL,
    CONSTRAINT check_limite
    CHECK(limite_publico > 0)
);

CREATE TABLE eventos(
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    descricao VARCHAR(200) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    data_inicio DATETIME NOT NULL,
    data_termino DATETIME NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'Agendado',
    fk_id_organizador INT NOT NULL,
    fk_id_local INT NOT NULL,
    CONSTRAINT check_data
    CHECK(data_termino > data_inicio),
    CONSTRAINT check_status_evento
    CHECK(status IN ('Agendado', 'Em andamento', 'Encerrado', 'Cancelado')),
    CONSTRAINT fk_id_organizador 
    FOREIGN KEY (fk_id_organizador) REFERENCES organizadores(id_organizador),
    CONSTRAINT fk_id_local
    FOREIGN KEY (fk_id_local) REFERENCES locais(id_local)
);

CREATE TABLE lotes(
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    tipo_lote VARCHAR(30) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade_total INT NOT NULL,
    qtd_disponivel INT NOT NULL,
    comeco_venda DATETIME NOT NULL,
    fim_venda DATETIME NOT NULL,
    fk_id_evento INT NOT NULL,
    CONSTRAINT fk_id_evento
    FOREIGN KEY (fk_id_evento) REFERENCES eventos(id_evento),
    CONSTRAINT check_preco
    CHECK(preco_unitario >= 0),
    CONSTRAINT check_validade
    CHECK(fim_venda > comeco_venda),
    CONSTRAINT check_quantidade_lote
    CHECK(quantidade_total >0 AND qtd_disponivel >= 0 AND qtd_disponivel <= quantidade_total)
);

CREATE TABLE participantes(
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    cpf VARCHAR(11) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE pedidos(
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    status VARCHAR(10) NOT NULL DEFAULT 'Pendente',
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    taxa_de_servico DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    fk_id_participante INT NOT NULL,
    CONSTRAINT fk_id_participante
    FOREIGN KEY (fk_id_participante) REFERENCES participantes(id_participante),
    CONSTRAINT check_status_pedido
    CHECK(status IN('Pendente', 'Pago', 'Cancelado', 'Estornado')),
    CONSTRAINT check_valor_total
    CHECK(valor_total >= 0),
    CONSTRAINT check_taxa_servico
    CHECK(taxa_de_servico >= 0)
);

CREATE TABLE itens_pedidos(
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    quantidade INT NOT NULL,
    fk_id_pedido INT NOT NULL,
    fk_id_lote INT NOT NULL,
    CONSTRAINT fk_id_pedido
    FOREIGN KEY (fk_id_pedido) REFERENCES pedidos(id_pedido),
    CONSTRAINT fk_id_lote
    FOREIGN KEY (fk_id_lote) REFERENCES lotes(id_lote),
    CONSTRAINT check_quantidade_item
    CHECK(quantidade > 0)
);

CREATE TABLE pagamentos(
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    forma_pagamento VARCHAR(20) NOT NULL,
    data_pagamento DATETIME NOT NULL,
    valor_liquido DECIMAL(10,2) NOT NULL,
    fk_pagamentos_pedido INT NOT NULL UNIQUE,
    CONSTRAINT fk_pagamentos_pedido
    FOREIGN KEY (fk_pagamentos_pedido) REFERENCES pedidos(id_pedido),
    CONSTRAINT check_forma_pagamento
    CHECK(forma_pagamento IN ('PIX', 'Cartão de Crédito', 'Boleto')),
    CONSTRAINT check_valor_liquido
    CHECK(valor_liquido >= 0)
);

CREATE TABLE log_alteracao_preco(
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(100) NOT NULL,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    preco_antigo DECIMAL(10,2) NOT NULL,
    preco_novo DECIMAL(10,2) NOT NULL,
    fk_log_lote INT NOT NULL,
    CONSTRAINT fk_log_lote
    FOREIGN KEY (fk_log_lote) REFERENCES lotes(id_lote)
);

CREATE INDEX idx_status_pedidos
ON pedidos(status);

CREATE INDEX idx_status_eventos
ON eventos(status);

CREATE INDEX idx_data_inicio
ON eventos(data_inicio);