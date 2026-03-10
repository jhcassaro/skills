#!/bin/bash

# =============================================================
# setup.sh — Cria o repositório "skills" no GitHub e faz push
# Requisitos: gh CLI instalado e autenticado (gh auth login)
# =============================================================

set -e

REPO_NAME="skills"
REPO_DESC="Biblioteca pessoal de skills reutilizáveis — agnóstica de LLM e sistema"

echo "🚀 Iniciando setup do repositório de skills..."
echo ""

# Verifica se o gh está instalado
if ! command -v gh &> /dev/null; then
  echo "❌ GitHub CLI (gh) não encontrado. Instale com: brew install gh"
  exit 1
fi

# Verifica se está autenticado
if ! gh auth status &> /dev/null; then
  echo "🔐 Você precisa autenticar no GitHub CLI primeiro."
  echo "   Rode: gh auth login"
  exit 1
fi

# Inicializa o git
echo "📁 Inicializando repositório git local..."
git init
git add .
git commit -m "feat: initial skills library

- system-prompt-base: estrutura base para qualquer system prompt
- agente-ecommerce: agente de atendimento com CDC brasileiro
- structured-output: forçar JSON confiável em qualquer LLM
- api-rest-fastify: padrões API REST com Fastify + Railway
- prisma-patterns: Prisma ORM com fixes e boas práticas"

# Cria o repositório no GitHub e faz push
echo ""
echo "☁️  Criando repositório '$REPO_NAME' no GitHub..."
gh repo create "$REPO_NAME" \
  --public \
  --description "$REPO_DESC" \
  --source=. \
  --remote=origin \
  --push

echo ""
echo "✅ Repositório criado com sucesso!"
echo ""

# Pega o username atual
GITHUB_USER=$(gh api user --jq '.login')
echo "🔗 Acesse em: https://github.com/$GITHUB_USER/$REPO_NAME"
echo ""
echo "📦 Para baixar como ZIP:"
echo "   https://github.com/$GITHUB_USER/$REPO_NAME/archive/refs/heads/main.zip"
echo ""
echo "📖 URL raw de uma skill (exemplo):"
echo "   https://raw.githubusercontent.com/$GITHUB_USER/$REPO_NAME/main/skills/prompts-e-agentes/system-prompt-base/SKILL.md"
