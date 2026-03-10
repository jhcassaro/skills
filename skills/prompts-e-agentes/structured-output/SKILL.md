# Skill: Structured Output (JSON confiável)

## Objetivo
Técnicas para forçar saída JSON válida e previsível em qualquer LLM, independente da plataforma.

## Contexto
Use quando sua aplicação depende de respostas estruturadas de um LLM para processar automaticamente — APIs, automações n8n, pipelines de dados, ou qualquer fluxo que não tolera texto livre.

## Instruções

### Técnica 1 — Instrução explícita no system prompt

```markdown
Responda SOMENTE com JSON válido. Não inclua explicações, markdown, ```json, ou qualquer texto fora do objeto JSON.

Schema esperado:
{
  "campo1": "string",
  "campo2": number,
  "campo3": ["array", "de", "strings"],
  "campo4": {
    "subcampo": "string"
  }
}
```

### Técnica 2 — Few-shot com exemplos

```markdown
Extraia as informações do texto e retorne JSON.

Exemplo:
Input: "Pedro, 28 anos, mora em São Paulo, trabalha como dev"
Output: {"nome": "Pedro", "idade": 28, "cidade": "São Paulo", "profissao": "dev"}

Agora processe:
Input: "[TEXTO_DO_USUARIO]"
Output:
```

### Técnica 3 — Validação e retry em código

```typescript
async function getLLMJson<T>(prompt: string, schema: object, maxRetries = 3): Promise<T> {
  for (let attempt = 0; attempt < maxRetries; attempt++) {
    const response = await llm.complete(prompt);
    try {
      // Remove markdown code blocks se existirem
      const cleaned = response
        .replace(/```json\n?/g, '')
        .replace(/```\n?/g, '')
        .trim();
      const parsed = JSON.parse(cleaned);
      return parsed as T;
    } catch (e) {
      if (attempt === maxRetries - 1) throw new Error(`JSON inválido após ${maxRetries} tentativas`);
      // Adiciona instrução de correção no retry
      prompt += `\n\nSua resposta anterior não era JSON válido. Retorne APENAS o objeto JSON, sem texto adicional.`;
    }
  }
  throw new Error('Falha ao obter JSON válido');
}
```

### Técnica 4 — Usar structured outputs nativos (quando disponível)

```typescript
// OpenAI / compatível
const response = await openai.chat.completions.create({
  model: "gpt-4o",
  messages: [{ role: "user", content: prompt }],
  response_format: { type: "json_object" }  // força JSON
});

// Anthropic Claude (via tool use)
const response = await anthropic.messages.create({
  model: "claude-opus-4-6",
  tools: [{
    name: "extract_data",
    description: "Extrai dados estruturados",
    input_schema: {
      type: "object",
      properties: {
        campo1: { type: "string" },
        campo2: { type: "number" }
      },
      required: ["campo1"]
    }
  }],
  tool_choice: { type: "tool", name: "extract_data" }
});
```

## Variantes
- **Schema simples:** Técnica 1 é suficiente na maioria dos casos
- **Alta confiabilidade:** Combine Técnica 1 + Técnica 3 (retry com validação)
- **Claude:** Prefira Técnica 4 com tool use para máxima confiabilidade
- **Dados sensíveis/complexos:** Use Zod para validação pós-parse

## Exemplos de uso

```typescript
// Com Zod para validação tipada
import { z } from 'zod';

const ProductSchema = z.object({
  name: z.string(),
  price: z.number().positive(),
  category: z.enum(['electronics', 'clothing', 'food']),
  inStock: z.boolean()
});

const json = await getLLMJson(prompt, ProductSchema);
const product = ProductSchema.parse(json); // lança erro se inválido
```

## Notas e avisos
- ⚠️ Nunca confie em JSON de LLM sem validação — sempre use try/catch ou Zod
- 💡 Arrays vazios `[]` e `null` são armadilhas comuns — defina comportamento explicitamente
- 💡 Para schemas grandes, considere dividir em múltiplas chamadas menores
- ⚠️ Modelos menores (< 7B) têm dificuldade com schemas complexos — simplifique

## Referências
- [OpenAI Structured Outputs](https://platform.openai.com/docs/guides/structured-outputs)
- [Anthropic Tool Use](https://docs.anthropic.com/en/docs/tool-use)
- [Zod](https://zod.dev)
