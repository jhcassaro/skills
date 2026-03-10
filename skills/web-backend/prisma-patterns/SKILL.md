# Skill: Prisma ORM Patterns

## Objetivo
Padrões de uso do Prisma ORM com TypeScript, incluindo fixes para problemas conhecidos e boas práticas de query.

## Contexto
Use ao configurar Prisma em um novo projeto ou ao resolver problemas comuns como campos opcionais nulos, relações aninhadas e performance de queries.

## Instruções

### Setup inicial

```bash
npm install prisma @prisma/client
npx prisma init --datasource-provider postgresql
```

### Singleton do PrismaClient (evita conexões múltiplas em dev)

```typescript
// src/lib/prisma.ts
import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient({
    log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
  });

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;
```

### Fix: campo opcional retornando null (ex: varianteId)

Problema comum: campos opcionais no schema retornam `null` no TypeScript, mas você precisa de `undefined` ou de lidar com o null.

```typescript
// Schema Prisma
model Produto {
  id         String  @id @default(cuid())
  nome       String
  varianteId String? // opcional — pode ser null
  variante   Variante? @relation(fields: [varianteId], references: [id])
}

// ❌ Problema: varianteId é null, não undefined
const produto = await prisma.produto.findUnique({ where: { id } });
const varianteId = produto?.varianteId; // string | null — pode quebrar lógica

// ✅ Fix 1: conversão explícita
const varianteId = produto?.varianteId ?? undefined;

// ✅ Fix 2: usando ?? no uso direto
await minhaFuncao(produto.varianteId ?? undefined);

// ✅ Fix 3: helper genérico
function nullToUndefined<T>(value: T | null): T | undefined {
  return value === null ? undefined : value;
}
const varianteId = nullToUndefined(produto.varianteId);
```

### Queries com relações aninhadas

```typescript
// Buscar produto com variante e categoria
const produto = await prisma.produto.findUnique({
  where: { id },
  include: {
    variante: true,
    categoria: {
      select: { id: true, nome: true } // selecione apenas o que precisa
    }
  }
});

// Criar com relação aninhada
const pedido = await prisma.pedido.create({
  data: {
    clienteId: 'abc123',
    itens: {
      create: [
        { produtoId: 'prod1', quantidade: 2, preco: 99.90 },
        { produtoId: 'prod2', quantidade: 1, preco: 49.90 }
      ]
    }
  },
  include: { itens: true }
});
```

### Transações

```typescript
// Transação atômica — se uma falhar, tudo reverte
const [pedido, estoque] = await prisma.$transaction([
  prisma.pedido.create({ data: pedidoData }),
  prisma.produto.update({
    where: { id: produtoId },
    data: { estoque: { decrement: quantidade } }
  })
]);

// Transação interativa (mais controle)
const resultado = await prisma.$transaction(async (tx) => {
  const produto = await tx.produto.findUnique({ where: { id: produtoId } });
  if (!produto || produto.estoque < quantidade) {
    throw new Error('Estoque insuficiente');
  }
  return tx.pedido.create({ data: pedidoData });
});
```

### Paginação padrão

```typescript
interface PaginationParams {
  page?: number;
  limit?: number;
}

async function paginate<T>(
  model: any,
  where: object = {},
  { page = 1, limit = 20 }: PaginationParams
) {
  const skip = (page - 1) * limit;
  const [data, total] = await prisma.$transaction([
    model.findMany({ where, skip, take: limit, orderBy: { createdAt: 'desc' } }),
    model.count({ where })
  ]);
  return {
    data,
    meta: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit)
    }
  };
}

// Uso
const resultado = await paginate(prisma.produto, { ativo: true }, { page: 2, limit: 10 });
```

### Soft delete pattern

```typescript
// Schema
model Produto {
  id        String   @id @default(cuid())
  nome      String
  deletedAt DateTime? // null = ativo, data = deletado
}

// Middleware para filtrar deletados automaticamente
prisma.$use(async (params, next) => {
  if (params.model === 'Produto') {
    if (params.action === 'findMany' || params.action === 'findFirst') {
      params.args.where = { ...params.args.where, deletedAt: null };
    }
  }
  return next(params);
});

// Soft delete
await prisma.produto.update({
  where: { id },
  data: { deletedAt: new Date() }
});
```

## Variantes
- **Com Supabase:** Use `DATABASE_URL` com connection pooling (`?pgbouncer=true&connection_limit=1`)
- **Com Railway PostgreSQL:** Adicione `?sslmode=require` na DATABASE_URL
- **Multi-tenant:** Use Row Level Security (RLS) do PostgreSQL + Prisma middleware

## Notas e avisos
- ⚠️ Nunca instancie `new PrismaClient()` em múltiplos lugares — use o singleton
- 💡 Use `select` ao invés de `include` quando precisar de apenas alguns campos — muito mais performático
- ⚠️ `prisma.$transaction` tem timeout padrão de 5s — ajuste para operações longas
- 💡 Rode `npx prisma studio` para inspecionar o banco visualmente em dev

## Referências
- [Prisma Docs](https://www.prisma.io/docs)
- [Prisma Best Practices](https://www.prisma.io/docs/guides/performance-and-optimization)
