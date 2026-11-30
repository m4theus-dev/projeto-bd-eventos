# Plataforma de Gestão de Eventos e Ingressos

Projeto de banco de dados relacional para gerenciar organizadores, locais, eventos, lotes de ingressos, participantes, pedidos, pagamentos e o histórico de alterações de preços.

## Integrantes do Grupo

- Alexandre Gomes de Oliveira — RGM:
- Bruno Rodrigues dos Santos — RGM: 11261104757
- Felipe Wu — RGM: 11261102643
- Matheus dos Santos Fernandes — RGM: 11261505622

## Ambiente Utilizado

- SGBD: MySQL 8.0.46.
- Ferramenta: MySQL Workbench 8.0.46.

## Ordem de Execução dos Scripts

Execute os scripts nesta ordem, em uma conexão MySQL:

1. `02_scripts/01_ddl_estrutura.sql` — cria o banco de dados, as tabelas, as constraints e os índices.
2. `02_scripts/02_dml_carga.sql` — insere os dados de exemplo.
3. `02_scripts/03_objetos_prog.sql` — cria as views, functions, stored procedures e triggers.
4. `02_scripts/04_dql_consultas.sql` — executa as consultas analíticas.

## Justificativa dos Índices

- `idx_status_pedidos`: Criado na coluna `status` da tabela `pedidos` para acelerar consultas que filtram pedidos por situação, como a identificação de pedidos pagos ou pendentes.
- `idx_status_eventos`: Criado na coluna `status` da tabela `eventos` para acelerar buscas de eventos filtradas pela situação, como eventos agendados ou encerrados.
- `idx_data_inicio`: Criado na coluna `data_inicio` da tabela `eventos` para acelerar consultas que filtram eventos por período e ordenam os resultados pela data de início.
