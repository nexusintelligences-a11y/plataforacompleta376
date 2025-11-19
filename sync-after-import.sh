#!/bin/bash
#
# ============================================================================
# SCRIPT DE SINCRONIZAÇÃO PÓS-IMPORTAÇÃO
# ============================================================================
# Executa a sincronização automática de submissions do Supabase com leads
# após uma importação do GitHub.
#
# USO:
#   1. Certifique-se de que o servidor está rodando (npm run dev)
#   2. Execute: bash sync-after-import.sh
#
# O QUE FAZ:
#   - Aguarda o servidor estar pronto
#   - Sincroniza todas as submissions do Supabase
#   - Aplica etiquetas WhatsApp com cores corretas
#   - 🟢 Verde = Aprovado | 🔴 Vermelho = Reprovado
# ============================================================================

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  🔄 SINCRONIZAÇÃO PÓS-IMPORTAÇÃO - INICIANDO...               ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Função para verificar se o servidor está rodando
wait_for_server() {
  echo "⏳ Aguardando servidor iniciar na porta 5000..."
  local max_attempts=30
  local attempt=0
  
  while [ $attempt -lt $max_attempts ]; do
    if curl -s http://localhost:5000/api/health > /dev/null 2>&1; then
      echo "✅ Servidor está rodando!"
      return 0
    fi
    
    attempt=$((attempt + 1))
    echo "   Tentativa $attempt/$max_attempts..."
    sleep 2
  done
  
  echo "❌ Timeout: Servidor não iniciou em 60 segundos"
  echo "   Por favor, execute 'npm run dev' em outro terminal e tente novamente"
  return 1
}

# Aguardar servidor
if ! wait_for_server; then
  exit 1
fi

echo ""
echo "🔄 Executando sincronização de formulários..."
echo ""

# Executar sincronização
response=$(curl -s -X POST http://localhost:5000/api/whatsapp-complete/sync-from-supabase/quick -H "Content-Type: application/json")

# Verificar se teve sucesso
if echo "$response" | grep -q '"success":true'; then
  total_found=$(echo "$response" | grep -o '"totalFound":[0-9]*' | grep -o '[0-9]*')
  processed=$(echo "$response" | grep -o '"processedCount":[0-9]*' | grep -o '[0-9]*')
  
  echo ""
  echo "╔════════════════════════════════════════════════════════════════╗"
  echo "║  ✅ SINCRONIZAÇÃO CONCLUÍDA COM SUCESSO!                      ║"
  echo "╚════════════════════════════════════════════════════════════════╝"
  echo ""
  echo "📊 RESUMO:"
  echo "   • Submissions encontradas no Supabase: $total_found"
  echo "   • Leads sincronizados com sucesso: $processed"
  echo ""
  echo "🏷️  ETIQUETAS APLICADAS:"
  echo "   🟢 Verde = Formulário aprovado (passed: true)"
  echo "   🔴 Vermelho = Formulário reprovado (passed: false)"
  echo "   ⚪ Cinza = Sem formulário ou incompleto"
  echo ""
  echo "✨ Próximos passos:"
  echo "   1. Acesse o WhatsApp Dashboard"
  echo "   2. Veja as etiquetas coloridas nos contatos"
  echo "   3. Pronto! Sistema 100% configurado"
  echo ""
else
  echo ""
  echo "❌ Erro na sincronização:"
  echo "$response"
  echo ""
  exit 1
fi
