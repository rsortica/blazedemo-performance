# Plano de Teste de Performance — BlazDemo

## 1. Informações Gerais

| Campo | Valor |
|-------|-------|
| **Aplicação** | BlazDemo (https://www.blazedemo.com) |
| **Tipo de Teste** | Carga (Load Test) + Pico (Spike Test) |
| **Ferramenta** | Apache JMeter 5.6.3 |
| **Ambiente** | Produção pública (demo) |
| **Data** | Abril 2025 |

## 2. Cenário de Teste

### Fluxo: Compra de Passagem Aérea

| Passo | Ação | Endpoint | Método | Validações |
|-------|------|----------|--------|-----------|
| 1 | Acessar Home Page | `/` | GET | Status 200 + "BlazeDemo" no body |
| 2 | Buscar Voos | `/reserve.php` | POST | Status 200 + "Choose This Flight" |
| 3 | Selecionar Voo | `/purchase.php` | POST | Status 200 + "Your flight from" |
| 4 | Confirmar Compra | `/confirmation.php` | POST | Status 200 + "Thank you for your purchase today!" |

### Dados de Entrada

**Parâmetros do POST /reserve.php:**
- `fromPort`: Cidade de origem (Paris, London, Portland, etc.)
- `toPort`: Cidade de destino (Buenos Aires, New York, Rome, etc.)

**Parâmetros do POST /confirmation.php:**
- `inputName`, `address`, `city`, `state`, `zipCode`
- `cardType`, `creditCardNumber`, `creditCardMonth`, `creditCardYear`, `nameOnCard`

## 3. Critério de Aceitação

- **Throughput:** ≥ 250 req/s sustentado
- **P90 Response Time:** < 2.000ms (2 segundos)
- **Error Rate:** < 1%

## 4. Configurações dos Testes

### 4.1 Teste de Carga

```
Objetivo: Verificar comportamento sob carga sustentada
Usuários: 250 VUs (Virtual Users)
Ramp-up: 300 segundos
Duração estável: 600 segundos
Total: 900 segundos (15 min)
Think Time: 1.000ms ± 200ms (Gaussiano)
Throughput Alvo: 15.000 req/min (via Constant Throughput Timer)
```

**Cálculo de usuários:**
- Tempo médio de ciclo completo ≈ 5s (4 steps × ~1s + think times)
- Para 250 req/s: 250 × 5 / (4 steps) ≈ 312 req totais/ciclo
- Estimativa conservadora: 250 VUs com Constant Throughput Timer de 15.000/min

### 4.2 Teste de Pico

```
Objetivo: Verificar resiliência a picos repentinos de tráfego

Fase 1 - Baseline:
  Usuários: 100 | Ramp-up: 30s | Duração: 120s | Delay: 0s

Fase 2 - Spike:
  Usuários: 500 | Ramp-up: 10s | Duração: 60s | Delay: 120s

Fase 3 - Normalização:
  Usuários: 250 | Ramp-up: 30s | Duração: 180s | Delay: 180s
```

## 5. Métricas Coletadas

| Métrica | Descrição |
|---------|-----------|
| **Throughput** | Requisições processadas por segundo |
| **Response Time (Avg)** | Tempo médio de resposta |
| **Response Time P50** | Mediana dos tempos de resposta |
| **Response Time P90** | 90% das requisições abaixo deste tempo |
| **Response Time P99** | 99% das requisições abaixo deste tempo |
| **Error Rate** | % de requisições com erro |
| **Connect Time** | Tempo de estabelecimento de conexão |
| **Latency** | Time to First Byte (TTFB) |

## 6. Riscos e Mitigações

| Risco | Probabilidade | Impacto | Mitigação |
|-------|--------------|---------|-----------|
| Servidor indisponível | Alta | Alto | Continue on error; monitorar disponibilidade |
| Rate limiting externo | Alta | Alto | Executar em horários de menor uso |
| Falsos positivos por rede | Média | Médio | Múltiplas execuções; comparar resultados |
| Ambiente compartilhado | Alta | Alto | Documentar limitações do ambiente demo |

## 7. Critérios de Parada

O teste deve ser interrompido manualmente se:
- Taxa de erros ultrapassar 50%
- Servidor retornar erros de conexão recusada por > 60s consecutivos
- P99 ultrapassar 30 segundos
