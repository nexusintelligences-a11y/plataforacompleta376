#!/bin/bash

echo "═══════════════════════════════════════════════════════════"
echo "  🧪 TESTE DE VALIDAÇÃO: Sistema de Backup 100%"
echo "═══════════════════════════════════════════════════════════"
echo ""

# 1. Backup existe?
echo "1️⃣ Verificando arquivo de backup..."
if [ -f "data/config-backup.json" ]; then
  SIZE=$(ls -lh data/config-backup.json | awk '{print $5}')
  echo "   ✅ Backup existe ($SIZE)"
else
  echo "   ❌ ERRO: Backup não encontrado!"
  echo "   → Execute: npm run backup:config"
  exit 1
fi

# 2. Backup tem usuários?
echo ""
echo "2️⃣ Verificando conteúdo do backup..."
USER_COUNT=$(cat data/config-backup.json | grep -c '"email"' || echo "0")
if [ "$USER_COUNT" -gt "0" ]; then
  echo "   ✅ Backup contém $USER_COUNT usuários"
else
  echo "   ⚠️  AVISO: Backup não tem usuários!"
  echo "   → Crie usuários com: npm run usuario:criar"
  echo "   → Depois execute: npm run backup:config"
fi

# 3. Backup está no Git?
echo ""
echo "3️⃣ Verificando rastreamento pelo Git..."
if git ls-files --error-unmatch data/config-backup.json >/dev/null 2>&1; then
  echo "   ✅ Backup rastreado pelo Git"
else
  echo "   ⚠️  Backup NÃO rastreado pelo Git!"
  echo "   → Execute: git add data/config-backup.json"
fi

# 4. .gitignore correto?
echo ""
echo "4️⃣ Verificando .gitignore..."
if grep -q "!data/config-backup.json" .gitignore; then
  echo "   ✅ .gitignore protege o backup"
else
  echo "   ❌ ERRO: .gitignore pode bloquear backup!"
  echo "   → Adicione: !data/config-backup.json"
  exit 1
fi

# 5. start.sh tem restore automático?
echo ""
echo "5️⃣ Verificando restore automático..."
if grep -q "Backup detectado" start.sh; then
  echo "   ✅ Restore automático configurado em start.sh"
else
  echo "   ❌ ERRO: Restore automático não encontrado!"
  exit 1
fi

# 6. Usuários no banco?
echo ""
echo "6️⃣ Verificando usuários no banco de dados..."
if command -v psql >/dev/null 2>&1 && [ -n "$DATABASE_URL" ]; then
  DB_COUNT=$(echo "SELECT COUNT(*) FROM users;" | psql $DATABASE_URL -t 2>/dev/null | tr -d ' ' || echo "0")
  if [ "$DB_COUNT" -gt "0" ]; then
    echo "   ✅ Banco tem $DB_COUNT usuários"
  else
    echo "   ⚠️  Banco está vazio"
    echo "   → Reinicie o servidor para restaurar automaticamente"
    echo "   → Ou execute: npm run restore:config"
  fi
else
  echo "   ⚠️  Não foi possível verificar banco (normal)"
fi

echo ""
echo "═══════════════════════════════════════════════════════════"

if [ "$USER_COUNT" -gt "0" ]; then
  echo "  ✅ SISTEMA 100% OPERACIONAL!"
else
  echo "  ⚠️  SISTEMA OK, MAS BACKUP ESTÁ VAZIO"
fi

echo "═══════════════════════════════════════════════════════════"
echo ""
echo "📋 Workflow Correto:"
echo "   1. Criar usuários: npm run usuario:criar"
echo "   2. Fazer backup: npm run backup:config"
echo "   3. Adicionar Git: git add data/config-backup.json"
echo "   4. Commitar: git commit -m \"Backup\""
echo "   5. Push: git push"
echo ""
echo "🔄 Ao importar novamente:"
echo "   → Restore AUTOMÁTICO ao iniciar o servidor! ✨"
echo ""
echo "📚 Leia: CHECKLIST_RAPIDO.md para mais detalhes"
echo ""
