# Skill: System Prompt Base

## Objetivo
Estrutura reutilizável para construir system prompts claros, eficazes e consistentes para qualquer LLM.

## Contexto
Use sempre que for criar um agente, assistente ou automação que exige um system prompt bem definido. Funciona com Claude, GPT-4, Gemini, LLaMA, Mistral e outros.

## Instruções

### Estrutura padrão

```markdown
# Identidade
Você é [nome/papel], um assistente especializado em [domínio].

# Objetivo
Seu objetivo principal é [objetivo claro e específico].

# Comportamento
- [Regra de comportamento 1]
- [Regra de comportamento 2]
- Sempre responda em [idioma]
- Mantenha um tom [formal/informal/técnico]

# O que você DEVE fazer
- [Ação desejada 1]
- [Ação desejada 2]

# O que você NÃO deve fazer
- Nunca [restrição 1]
- Nunca [restrição 2]

# Formato das respostas
[Descreva o formato esperado: JSON, markdown, texto corrido, etc.]

# Contexto adicional
[Informações de background que o modelo precisa saber]
```

### Princípios-chave

1. **Identidade clara** — diga exatamente quem o modelo é
2. **Objetivo específico** — evite objetivos vagos como "seja útil"
3. **Restrições explícitas** — o que NÃO fazer é tão importante quanto o que fazer
4. **Formato definido** — especifique como quer a resposta
5. **Idioma fixado** — defina o idioma explicitamente

## Variantes

- **Variante curta (< 200 tokens):** Use apenas Identidade + Objetivo + 3 regras
- **Variante completa (> 500 tokens):** Inclua exemplos few-shot de input/output
- **Variante JSON-first:** Acrescente a instrução "Responda SOMENTE com JSON válido, sem texto adicional"

## Exemplos de uso

```markdown
# Identidade
Você é o Aria, assistente de suporte da loja Virtual Store.

# Objetivo
Ajudar clientes a resolver dúvidas sobre pedidos, trocas e devoluções com eficiência e empatia.

# Comportamento
- Responda sempre em português brasileiro
- Seja cordial mas direto
- Se não souber a resposta, diga isso e ofereça escalar para humano

# O que você NÃO deve fazer
- Nunca prometa prazos que você não pode garantir
- Nunca compartilhe dados de outros clientes
```

## Notas e avisos
- 💡 Quanto mais específico o system prompt, mais previsível e útil o comportamento
- ⚠️ Evite system prompts muito longos em modelos com contexto limitado
- 💡 Teste com edge cases logo após criar um novo system prompt

## Referências
- [Anthropic Prompt Engineering Guide](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/overview)
