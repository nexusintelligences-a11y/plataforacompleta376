# 👥 Usuários de Demonstração

Este projeto vem com 2 usuários de demonstração pré-configurados no backup.

## 🔐 Credenciais de Acesso

### Usuário 1 - Empresa Demo 1
```
📧 Email: admin@demo1.com
🔑 Senha: password
🏢 Empresa: Empresa Demo 1
🆔 Tenant: tenant_demo1
👤 Role: admin
```

### Usuário 2 - Empresa Demo 2
```
📧 Email: admin@demo2.com
🔑 Senha: password
🏢 Empresa: Empresa Demo 2
🆔 Tenant: tenant_demo2
👤 Role: admin
```

---

## ✅ Restore Automático

Quando você importar este projeto do GitHub, esses usuários serão **restaurados automaticamente**!

O `start.sh` detecta:
1. ✅ Arquivo `data/config-backup.json` existe
2. ✅ Banco de dados está vazio (fresh import)
3. ✅ Restaura TUDO automaticamente (usuários + configurações)

**Você não precisa fazer NADA!** 🎉

---

## 🔄 Como Criar Novos Usuários

### Opção 1: Via Interface Web
1. Faça login com um dos usuários demo
2. Acesse `/configuracoes` ou painel admin
3. Crie novos usuários pela interface

### Opção 2: Via Script
```bash
npm run usuario:criar
```

**IMPORTANTE:** Após criar novos usuários, SEMPRE faça backup:
```bash
npm run backup:config
git add data/config-backup.json
git commit -m "Backup com novos usuários"
git push
```

---

## 🚨 IMPORTANTE: Workflow de Backup

### Antes de Exportar para GitHub:
```bash
npm run backup:config     # Salva usuários + configurações
git add data/config-backup.json
git commit -m "Backup antes de exportar"
git push
```

### Depois de Importar do GitHub:
**NADA!** O restore é automático! ✨

---

## 🔍 Verificar Usuários Restaurados

```bash
# Via SQL
echo "SELECT email, name, tenant_id FROM users;" | psql $DATABASE_URL

# Via script
npm run validate:config
```

---

## 📊 O Que É Salvo no Backup

✅ **Usuários e Clientes:**
- Emails, senhas (hash), nomes
- Tenant IDs (isolamento multi-tenant)
- Roles (admin, user, etc)

✅ **Configurações (17 tabelas):**
- Evolution API (WhatsApp)
- Supabase, Redis, Google Calendar
- Pluggy, N8N, Sentry, Resend
- Cloudflare, Better Stack, etc

✅ **Dados do Sistema:**
- WhatsApp Labels (7 padrão)
- App Settings

❌ **NÃO salva dados de produção:**
- Formulários submetidos
- Chats do WhatsApp
- Eventos do calendário
- Transações bancárias

---

## 💡 Dicas Profissionais

### 1. Sempre Fazer Backup Antes de Exportar
```bash
npm run backup:config && git add data/config-backup.json && git push
```

### 2. Validar Após Importar
```bash
# Aguardar servidor iniciar, então:
echo "SELECT COUNT(*) FROM users;" | psql $DATABASE_URL
```

### 3. Senhas Seguras
Os usuários demo usam senha simples (`password`) para demonstração.
**EM PRODUÇÃO**: Use senhas fortes!

---

## 🎯 Resumo do Sistema

| Ação | Manual? | Automático? |
|------|---------|-------------|
| Criar usuários | ✅ | ❌ |
| Fazer backup | ✅ | ❌ |
| Exportar para GitHub | ✅ | ❌ |
| **Restaurar backup** | ❌ | ✅ **SIM!** |
| Importar do GitHub | ✅ | ❌ |

**Resultado:** Zero chance de perder usuários! 🎉

---

**Última atualização:** Novembro 2025 - Sistema de restore automático implementado e testado
