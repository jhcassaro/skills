# Skill: API REST com Fastify

## Objetivo
Padrões e estrutura para construir APIs REST robustas com Fastify, TypeScript e deploy no Railway.

## Contexto
Use ao iniciar um novo projeto de API ou ao padronizar endpoints em um projeto existente. Inclui estrutura de pastas, tratamento de erros, validação com Zod e configuração para Railway.

## Instruções

### Estrutura de pastas recomendada

```
src/
├── index.ts              # entry point
├── app.ts                # configuração do Fastify
├── routes/
│   ├── index.ts          # registra todas as rotas
│   └── [recurso].ts      # rotas por recurso
├── controllers/
│   └── [recurso].ts      # lógica dos endpoints
├── services/
│   └── [recurso].ts      # regras de negócio
├── repositories/
│   └── [recurso].ts      # acesso ao banco (Prisma)
├── schemas/
│   └── [recurso].ts      # schemas Zod + tipos
└── plugins/
    ├── cors.ts
    └── auth.ts
```

### Setup básico (app.ts)

```typescript
import Fastify from 'fastify';
import cors from '@fastify/cors';
import { routes } from './routes';

export async function buildApp() {
  const app = Fastify({
    logger: process.env.NODE_ENV !== 'production'
  });

  // Plugins
  await app.register(cors, {
    origin: process.env.ALLOWED_ORIGINS?.split(',') ?? ['*'],
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE']
  });

  // Rotas
  await app.register(routes, { prefix: '/api/v1' });

  // Health check
  app.get('/health', async () => ({ status: 'ok', ts: new Date().toISOString() }));

  // Error handler global
  app.setErrorHandler((error, request, reply) => {
    const statusCode = error.statusCode ?? 500;
    app.log.error(error);
    reply.status(statusCode).send({
      error: true,
      message: statusCode === 500 ? 'Erro interno do servidor' : error.message,
      code: error.code ?? 'INTERNAL_ERROR'
    });
  });

  return app;
}
```

### Rota padrão com validação Zod

```typescript
import { FastifyInstance } from 'fastify';
import { z } from 'zod';

const CreateUserSchema = z.object({
  name: z.string().min(2),
  email: z.string().email(),
  role: z.enum(['admin', 'user']).default('user')
});

export async function userRoutes(app: FastifyInstance) {
  // GET /users
  app.get('/users', async (request, reply) => {
    const users = await userService.findAll();
    return reply.send({ data: users, total: users.length });
  });

  // POST /users
  app.post('/users', async (request, reply) => {
    const body = CreateUserSchema.safeParse(request.body);
    if (!body.success) {
      return reply.status(400).send({
        error: true,
        message: 'Dados inválidos',
        details: body.error.flatten()
      });
    }
    const user = await userService.create(body.data);
    return reply.status(201).send({ data: user });
  });

  // GET /users/:id
  app.get<{ Params: { id: string } }>('/users/:id', async (request, reply) => {
    const user = await userService.findById(request.params.id);
    if (!user) return reply.status(404).send({ error: true, message: 'Usuário não encontrado' });
    return reply.send({ data: user });
  });
}
```

### Configuração Railway (railway.toml)

```toml
[build]
builder = "NIXPACKS"

[deploy]
startCommand = "node dist/index.js"
healthcheckPath = "/health"
healthcheckTimeout = 30
restartPolicyType = "ON_FAILURE"
restartPolicyMaxRetries = 3
```

### package.json scripts

```json
{
  "scripts": {
    "dev": "tsx watch src/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/index.js",
    "lint": "eslint src --ext .ts"
  }
}
```

## Variantes
- **Com autenticação JWT:** Adicione `@fastify/jwt` e plugin de auth
- **Com upload de arquivos:** Use `@fastify/multipart`
- **Com cache:** Adicione `@fastify/redis` para caching de responses

## Exemplos de uso

```bash
# Criar projeto
npm init -y
npm install fastify @fastify/cors zod
npm install -D typescript tsx @types/node

# Rodar em dev
npm run dev

# Build e deploy
npm run build
railway up
```

## Notas e avisos
- 💡 Use `tsx watch` em dev — é mais rápido que ts-node
- ⚠️ Sempre valide input com Zod antes de passar para o service
- 💡 Centralize o error handler no app.ts para consistência nas respostas
- 💡 O health check `/health` é obrigatório para o Railway funcionar corretamente

## Referências
- [Fastify Docs](https://fastify.dev/docs)
- [Railway Docs](https://docs.railway.app)
- [Zod](https://zod.dev)
