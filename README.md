# 📊 Testes de Performance - BlazeDemo (JMeter)

## 📌 Objetivo

Validar a performance da aplicação **BlazeDemo** simulando cenários de carga e picos de acesso, garantindo:

* Estabilidade sob carga
* Tempo de resposta aceitável
* Capacidade de recuperação após picos

---

## 🧪 Tipos de Teste

### 🔹 Load Test

Simula carga constante no sistema.

**Configuração:**

* 250 usuários simultâneos
* Ramp-up: 5 minutos
* Duração total: 15 minutos
* Meta: ~250 req/s

**Objetivo:**

* Validar comportamento em carga sustentada
* Garantir P90 < 2 segundos

---

### 🔹 Spike Test

Simula picos abruptos de tráfego.

**Fases:**

1. Baseline (100 usuários)
2. Spike (500 usuários)
3. Normalização (250 usuários)

**Objetivo:**

* Avaliar reação a picos repentinos
* Verificar recuperação do sistema

---

## 🗂️ Estrutura do Projeto

```
project-root/
│
├── tests/
│   ├── blazedemo_load_test.jmx
│   └── blazedemo_spike_test.jmx
│
├── data/
│   └── flight_routes.csv
│
├── reports/
│   ├── load-test/
│   └── spike-test/
│
└── README.md
```

---

## ⚙️ Pré-requisitos

* Java 8+
* Apache JMeter 5.6+

---

## ▶️ Como Executar (JMeter GUI)

1. Abrir o JMeter:

   ```
   jmeter.bat
   ```

   ou

   ```
   jmeter.sh
   ```

2. Abrir um teste:

    * `File → Open`
    * Selecionar:

        * `blazedemo_load_test.jmx` ou
        * `blazedemo_spike_test.jmx`

3. Executar:

    * Clique em **Start (▶️)**

---

## 📈 Gerar Relatório HTML

Após a execução:

1. Vá em:

   ```
   Tools → Generate HTML Report
   ```

2. Configure:

    * **Input File (.jtl):**

      ```
      reports/load-test/load_test_results.jtl
      ```

      ou

      ```
      reports/spike-test/spike_test_results.jtl
      ```

    * **Output Folder:**

      ```
      reports/load-test/html/
      ```

      ou

      ```
      reports/spike-test/html/
      ```

3. Clique em **Generate**

---

## 📊 Métricas Importantes

Avaliar no relatório HTML:

* **Response Time (P90 / P95)**
* **Throughput (req/s)**
* **Error Rate (%)**
* **Active Threads**
* **Latency**

---

## 🎯 Critérios de Sucesso (SLA)

| Métrica           | Meta                |
| ----------------- | ------------------- |
| Tempo de resposta | P90 < 2 segundos    |
| Erros             | < 1%                |
| Throughput        | ≥ 250 req/s         |
| Estabilidade      | Sem falhas críticas |

---

## 🛠️ Boas Práticas Aplicadas

* Uso de **Think Time**
* **Assertions HTTP (200 + conteúdo)**
* **Cache e Cookies habilitados**
* Simulação realista de usuário
* Separação por cenários (Load / Spike)

---

## ⚠️ Observações

* O listener **View Results Tree** deve permanecer **desabilitado** em testes de carga
* Execute preferencialmente em máquina dedicada
* Evite rodar outros processos pesados durante o teste

---

## 🚀 Próximos Passos (Evolução)

* Execução via CLI (automação)
* Integração com CI/CD
* Monitoramento com Grafana + InfluxDB
* Testes distribuídos (JMeter Cluster)

---
