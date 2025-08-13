# 📊 Análise de Performance do Programa de Fidelidade
Stack Utilizada: PostgreSQL (pgAdmin 4) · Power BI Desktop

## 📄 Relatório Final
O relatório foi estruturado em 3 páginas, contando uma história clara e coesa:

Performance do Programa (O "Quê?"): Apresenta os resultados e a saúde geral do programa.

Drivers de Performance (O "Porquê?"): Diagnostica as alavancas por trás dos resultados.

Resumo Executivo (O "E Agora?"): Sintetiza os achados e propõe ações estratégicas.

## 🎯 1. Objetivo do Projeto
Este projeto visa analisar o impacto de um novo programa de fidelidade no comportamento de compra dos clientes.

Principais metas:

Quantificar a mudança na receita por cliente (ARCF).

Identificar drivers dessa mudança (Frequência vs. Ticket Médio).

Detectar alterações no mix de produtos consumidos.

Fornecer recomendações estratégicas para o negócio.

## 🛠 2. Arquitetura da Solução e Fluxo de Dados
O projeto foi estruturado em etapas claras, desde o tratamento dos dados brutos até a visualização final no Power BI. O fluxo principal é: PostgreSQL → CSV → Power BI.

### 2.1. Backend – Preparação e Modelagem (PostgreSQL)
Base de análise: Tabela transacional única com ~40.000 registros de compras.

Período: 1 ano de dados pré-lançamento + 6 meses de dados pós-lançamento.

Estratégia: Para otimizar a performance, a lógica de negócio foi implementada em Views no PostgreSQL, entregando dados pré-agregados ao Power BI.


## 📊 Dicionário de Dados – `projetogab.fidelidade`

| 🏷️ Coluna                | 📄 Descrição                                                        |
|--------------------------|---------------------------------------------------------------------|
| `id_cliente`             | Identificador único do cliente                                      |
| `data_compra`            | Data da transação                                                   |
| `data_cadastro_programa` | Data de inscrição no programa (nulo se não inscrito)                |
| `valor_gasto`            | Valor monetário da compra                                           |
| `local_compra`           | Cidade/localidade da compra                                         |
| `tipo_produto`           | Categoria macro (Vestuário, Cuidados Pessoais, etc.)                |
| `nome_produto`           | Nome específico do produto                                          |

## 2.2. ETL – Power Query
Importação dos CSVs gerados pelas Views.

Tratamento e limpeza de dados com tipagem correta.

Uso de "Alterar Tipo com Localidade" para garantir consistência nos valores numéricos, corrigindo a interpretação de separadores decimais (ponto vs. vírgula).
## 📏 3. Glossário de Métricas e Análise dos Cálculos
---

## 📈 Métricas e Descrição dos Cálculos

| 📌 Métrica               | 📝 Descrição                                                      | 📊 Resultado |
|--------------------------|------------------------------------------------------------------|--------------|
| **ARCF Ponderado %**     | Variação da receita agregada pós vs. pré-inscrição               | **+21,13%**  |
| **Receita Último Mês**   | Faturamento total no mês mais recente                            | **R$ 1,94 M**|
| **MoM % Último Mês**     | Variação percentual da receita mês a mês                         | **+0,76%**   |
| **Delta Ticket Médio**   | Variação no valor médio por compra                               | **+22,52%**  |
| **Delta Frequência**     | Variação no nº médio de compras/mês                              | **-3,68%**   |

### Nota Metodológica sobre o ARCF:
Uma análise inicial utilizando uma média simples do ARCF por cliente resultou em +123%. No entanto, uma investigação mais aprofundada revelou que este número era distorcido por um pequeno grupo de clientes com crescimento excepcional (outliers). Para fornecer uma visão mais fiel do impacto no negócio como um todo, a métrica foi ajustada para um ARCF ponderado/agregado, resultando em +21,13%. Este número representa de forma muito mais precisa e defensável o impacto real e sustentável do programa na base de clientes.

## 🎬 4. Storytelling em 3 Atos
### 4.1. Página 1 – Performance do Programa (O “Quê?”)
Apresenta os KPIs principais e um gráfico de linha com média móvel de 3 meses para confirmar a tendência de crescimento sustentado, apesar das flutuações mensais.

### 4.2. Página 2 – Drivers (O “Porquê?”)
Diagnostica a origem do crescimento através de uma "equação visual" que compara o impacto positivo do Ticket Médio contra o impacto negativo da Frequência. O gráfico de barras detalha onde essa mudança ocorreu, mostrando a variação no mix de produtos.

### 4.3. Página 3 – Resumo Executivo (O “E Agora?”)
Sintetiza todos os achados em conclusões e ações estratégicas.

Diagnóstico Estratégico:

O sucesso do programa (ARCF de +21%) é sustentado por uma estratégia de valor, não de volume, com o Ticket Médio (+22,5%) compensando a queda na Frequência (-3,7%).

O programa está remodelando o perfil de consumo, com destaque para o crescimento em 'Cuidados Pessoais' (+1,77 p.p.).

Plano de Ação:

🎯 Capitalizar: Focar em cross-sell de 'Cuidados Pessoais'.

🔄 Recuperar: Criar uma régua de comunicação para reengajar clientes em 'Eletrônicos'.

Próximos Passos Analíticos:

💰 Medir ROI: Evoluir a métrica para APCF (Average Profit Change Factor), integrando os custos do programa.

🔍 Analisar Retenção/Churn: Investigar o comportamento dos clientes 'One-and-Done'.

## 💻 5. Estrutura do Repositório
```
├─ sql/
│  └─ views/
│     ├─ fidelidade_mensal.sql
│     ├─ fidelidade_clientes_metrics_v2.sql
│     ├─ ... (outros scripts .sql)
├─ data/           # CSVs exportados do PostgreSQL
├─ pbix/           # Arquivo Power BI final
└─ README.md
```
## 🗄 6. Scripts SQL e Medidas DAX
Os códigos completos para a criação das Views estão disponíveis na pasta /sql/views/. As medidas DAX foram criadas diretamente no Power BI para agregar e formatar os dados pré-processados.

## ⚠ 7. Limitações & Próximos Passos
Rentabilidade: A análise atual foca em receita. O próximo passo fundamental é integrar custos para cálculo de lucro real (APCF).

Significância Estatística: Para validar as conclusões com maior rigor, seria ideal conduzir testes A/B com um grupo de controle formal.

Segmentação Avançada: A análise pode ser aprofundada por clusters de clientes (RFM, demografia, etc.).

## 🛠 8. Ferramentas Utilizadas
Banco de Dados: PostgreSQL

ETL e Visualização: Power BI (Power Query, DAX)

Documentação: Markdown

---

## 🧮 Apêndice Técnico – Fórmulas e Detalhes de Cálculo

Esta seção documenta as fórmulas e a lógica utilizadas para cálculo das métricas apresentadas no dashboard, garantindo transparência e reprodutibilidade.

### 📐 Fórmulas das Métricas

| 📌 Métrica               | 🧾 Fórmula                                                                                       | 📝 Observação |
|--------------------------|------------------------------------------------------------------------------------------------|---------------|
| **ARCF Ponderado %**     | `((Receita_Pós - Receita_Pré) / Receita_Pré) * 100` ajustado pelo peso de cada cliente          | Peso = % de participação de cada cliente na receita total |
| **Receita Último Mês**   | `SUM(valor_gasto)` filtrando pelo mês mais recente                                              | Valores brutos, sem ajustes |
| **MoM % Último Mês**     | `((Receita_MêsAtual - Receita_MêsAnterior) / Receita_MêsAnterior) * 100`                        | Mede a variação percentual mês a mês |
| **Delta Ticket Médio**   | `((Ticket_Pós - Ticket_Pré) / Ticket_Pré) * 100`                                                 | Ticket Médio = Receita Total / Nº de Compras |
| **Delta Frequência**     | `((Freq_Pós - Freq_Pré) / Freq_Pré) * 100`                                                       | Frequência = Nº de Compras / Nº de Meses |

---

### ⚙️ Técnicas e Aplicações

- **PostgreSQL (Views e Pré-Aggregation)**  
  - Criação de *views* otimizadas para reduzir tempo de processamento no Power BI.  
  - Uso de funções de agregação (`SUM`, `AVG`, `COUNT`) e *window functions* para cálculos dinâmicos.  
  - Filtros por período pré e pós-inscrição no programa para comparações diretas.  

- **ETL – Power Query**  
  - Importação de *CSVs* gerados pelas *views* do PostgreSQL.  
  - Tipagem correta de campos (`Alterar Tipo com Localidade`) para evitar erros de separadores decimais.  
  - Remoção e tratamento de valores nulos em datas e valores monetários.  

- **DAX – Power BI**  
  - Criação de medidas personalizadas para KPIs como ARCF, MoM%, Ticket Médio e Frequência.  
  - Uso de funções como `CALCULATE`, `FILTER`, `DATEADD` e `DIVIDE` para análises comparativas e temporais.  
  - Criação de indicadores condicionais para destacar valores positivos (verde) e negativos (vermelho).  

---

🔍 **Nota Final:**  
Este apêndice garante que qualquer profissional consiga replicar os cálculos e entender o racional por trás dos indicadores apresentados, mantendo a consistência entre o backend (PostgreSQL) e a camada de visualização (Power BI).
