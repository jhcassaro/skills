# 🧠 Skills Library — jhcassaro

Biblioteca pessoal de skills reutilizáveis, agnóstica de LLM e sistema.
Cada skill contém instruções em Markdown (para humanos e LLMs) + metadados em JSON (para automações).

## 📁 Estrutura

```
skills/
├── prompts-e-agentes/     # Prompts, system prompts e agentes de IA
└── web-backend/           # Padrões de desenvolvimento web e backend
```

## 🚀 Como usar

### Em system prompts / LLMs
Aponte diretamente para o `SKILL.md` raw do GitHub:
```
https://raw.githubusercontent.com/jhcassaro/skills/main/skills/<categoria>/<skill>/SKILL.md
```

### Download local
```bash
git clone https://github.com/jhcassaro/skills.git
```
Ou baixe o ZIP pela interface do GitHub.

### Referenciar em automações (JSON)
```
https://raw.githubusercontent.com/jhcassaro/skills/main/skills/<categoria>/<skill>/skill.json
```

## ➕ Criar uma nova skill

1. Copie a pasta `_templates/` para a categoria correta
2. Renomeie a pasta com o nome da skill (kebab-case)
3. Edite `SKILL.md` e `skill.json`
4. Commit e push

## 📚 Skills disponíveis

### prompts-e-agentes
| Skill | Descrição |
|-------|-----------|
| [system-prompt-base](./skills/prompts-e-agentes/system-prompt-base/) | Estrutura base para qualquer system prompt |
| [agente-ecommerce](./skills/prompts-e-agentes/agente-ecommerce/) | Agente de atendimento para e-commerce |
| [structured-output](./skills/prompts-e-agentes/structured-output/) | Forçar saída JSON confiável em qualquer LLM |

### web-backend
| Skill | Descrição |
|-------|-----------|
| [api-rest-fastify](./skills/web-backend/api-rest-fastify/) | Padrões de API REST com Fastify |
| [prisma-patterns](./skills/web-backend/prisma-patterns/) | Padrões Prisma ORM com fixes conhecidos |

---
*Mantido por [@jhcassaro](https://github.com/jhcassaro)*
