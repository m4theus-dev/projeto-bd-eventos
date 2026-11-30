USE projeto_bd_eventos;

-- CONSULTA 1
-- Objetivo: Mostrar os ingressos comprados por cada participante.

SELECT pa.cpf, pa.email, e.titulo AS evento, l.tipo_lote, ip.quantidade, pe.status
FROM participantes pa
INNER JOIN pedidos pe
    ON pa.id_participante = pe.fk_id_participante
INNER JOIN itens_pedidos ip
    ON pe.id_pedido = ip.fk_id_pedido
INNER JOIN lotes l
    ON ip.fk_id_lote = l.id_lote
INNER JOIN eventos e
    ON l.fk_id_evento = e.id_evento;

    -- CONSULTA 2
-- Objetivo: Encontrar eventos sem ingressos vendidos em pedidos pagos.

SELECT e.id_evento, e.titulo
FROM eventos e

LEFT JOIN lotes l
    ON e.id_evento = l.fk_id_evento
LEFT JOIN itens_pedidos ip
    ON l.id_lote = ip.fk_id_lote
LEFT JOIN pedidos p
    ON ip.fk_id_pedido = p.id_pedido
    AND p.status = 'Pago'
GROUP BY e.id_evento, e.titulo
HAVING COUNT(p.id_pedido) = 0;

-- CONSULTA 3
-- Objetivo: Analisar as vendas e os preços médios por evento.

SELECT e.titulo AS evento, COUNT(DISTINCT p.id_pedido) AS pedidos_pagos, SUM(ip.quantidade) AS ingressos_vendidos, AVG(l.preco_unitario) AS preco_medio_lote
FROM eventos e
INNER JOIN lotes l
    ON e.id_evento = l.fk_id_evento
INNER JOIN itens_pedidos ip
    ON l.id_lote = ip.fk_id_lote
INNER JOIN pedidos p
    ON ip.fk_id_pedido = p.id_pedido
WHERE p.status = 'Pago'
GROUP BY e.id_evento, e.titulo
ORDER BY ingressos_vendidos DESC;

-- CONSULTA 4
-- Objetivo: Consultar a ocupação dos eventos em 2027.

SELECT e.titulo AS evento, e.data_inicio, fn_lotacao_percentual_evento(e.id_evento) AS percentual_ocupacao
FROM eventos e
WHERE e.data_inicio BETWEEN '2027-01-01 00:00:00'
AND '2027-12-31 23:59:59'
ORDER BY e.data_inicio ASC;

-- CONSULTA 5
-- Objetivo: Analisar os pagamentos por forma de pagamento.

SELECT forma_pagamento, COUNT(id_pagamento) AS quantidade_pagamentos, SUM(valor_liquido) AS total_liquidado, AVG(valor_liquido) AS media_liquidada
FROM pagamentos
GROUP BY forma_pagamento
ORDER BY total_liquidado DESC;