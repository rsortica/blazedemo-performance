#!/bin/bash
# =============================================================================
# BlazeDemo Performance Tests - Script de Execução
# =============================================================================
# Uso:
#   ./run_tests.sh load      → Executa apenas o Teste de Carga
#   ./run_tests.sh spike     → Executa apenas o Teste de Pico
#   ./run_tests.sh all       → Executa ambos os testes
#   ./run_tests.sh report    → Apenas gera relatórios HTML a partir dos .jtl existentes
# =============================================================================

set -euo pipefail

# ========================= CONFIG PADRÃO =========================
USERS=${USERS:-400}
RAMP=${RAMP:-300}
DURATION=${DURATION:-900}
THROUGHPUT_TARGET=250
P90_TARGET=2000

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JMETER_BIN="${JMETER_BIN:-$(command -v jmeter || true)}"

TEST_PLAN_DIR="${SCRIPT_DIR}/test-plan"
RESULTS_DIR="${SCRIPT_DIR}/results"
JTL_DIR="${RESULTS_DIR}/jtl"
HTML_DIR="${RESULTS_DIR}/html"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# ========================= CORES =========================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# =============================================================================
print_banner() {
  echo -e "${BLUE}"
  echo "╔══════════════════════════════════════════════════════════════╗"
  echo "║         BLAZEDEMO - PERFORMANCE TEST SUITE                  ║"
  echo "║         Cenário: Compra de Passagem Aérea                   ║"
  echo "║         Target: ${THROUGHPUT_TARGET} req/s | P90 < ${P90_TARGET} ms ║"
  echo "╚══════════════════════════════════════════════════════════════╝"
  echo -e "${NC}"
}

check_jmeter() {
  if [ -z "${JMETER_BIN}" ]; then
    echo -e "${RED}❌ JMeter não encontrado no PATH${NC}"
    exit 1
  fi
  echo -e "${GREEN}✓ JMeter: ${JMETER_BIN}${NC}"
}

prepare_dirs() {
  mkdir -p "${JTL_DIR}" "${HTML_DIR}"
}

run_test() {
  local test_type=$1
  local jmx_file="${TEST_PLAN_DIR}/blazedemo_${test_type}_test.jmx"

  if [ ! -f "$jmx_file" ]; then
    echo -e "${RED}❌ Arquivo não encontrado: $jmx_file${NC}"
    exit 1
  fi

  local jtl_file="${JTL_DIR}/${test_type}_${TIMESTAMP}.jtl"
  local report_dir="${HTML_DIR}/${test_type}_${TIMESTAMP}"

  echo -e "\n${CYAN}▶ Executando teste: ${test_type}${NC}"
  echo "Users=$USERS | Ramp=$RAMP | Duration=$DURATION"

  "${JMETER_BIN}" -n \
    -t "$jmx_file" \
    -l "$jtl_file" \
    -e -o "$report_dir" \
    -Jusers=$USERS \
    -Jramp=$RAMP \
    -Jduration=$DURATION

  echo -e "${GREEN}✓ Finalizado: $test_type${NC}"
  echo "JTL: $jtl_file"
  echo "HTML: $report_dir/index.html"

  generate_summary "$jtl_file"
}

generate_summary() {
  local file=$1

  echo -e "\n${YELLOW}Resumo do teste:${NC}"

  total=$(wc -l < "$file")
  errors=$(grep -c ",false" "$file" || true)

  error_rate=$(awk "BEGIN {printf \"%.2f\", ($errors/$total)*100}")

  echo "Total Requests: $total"
  echo "Erros: $errors (${error_rate}%)"

  validate_criteria "$error_rate"
}

validate_criteria() {
  local error_rate=$1

  echo -e "\n${CYAN}Validação:${NC}"

  status="APROVADO"

  if (( $(echo "$error_rate > 1" | bc -l) )); then
    status="REPROVADO"
  fi

  if [ "$status" == "APROVADO" ]; then
    echo -e "${GREEN}✔ TESTE APROVADO${NC}"
  else
    echo -e "${RED}❌ TESTE REPROVADO${NC}"
    echo -e "${YELLOW}Motivo: Taxa de erro acima do limite${NC}"
  fi
}

generate_reports_only() {
  echo -e "${CYAN}Gerando relatórios...${NC}"
  shopt -s globstar

  for jtl in "${JTL_DIR}"/**/*.jtl; do
    [ -f "$jtl" ] || continue
    out="${jtl%.jtl}_report"
    "${JMETER_BIN}" -g "$jtl" -o "$out"
    echo "✓ $out"
  done
}

# =============================================================================
# MAIN
# =============================================================================

print_banner
check_jmeter
prepare_dirs

case "${1:-all}" in
  load)
    run_test "load"
    ;;
  spike)
    run_test "spike"
    ;;
  all)
    run_test "load"
    sleep 10
    run_test "spike"
    ;;
  report)
    generate_reports_only
    ;;
  *)
    echo "Uso: $0 [load|spike|all|report]"
    exit 1
    ;;
esac

echo -e "\n${BLUE}Execução finalizada.${NC}"
