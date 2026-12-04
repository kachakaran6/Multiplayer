import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  await prisma.gameDefinition.upsert({
    where: { key: 'tic-tac-toe' },
    update: {
      displayName: 'Tic Tac Toe',
      enabled: true,
      rankingEnabled: true,
      rulesVersion: 1,
    },
    create: {
      key: 'tic-tac-toe',
      displayName: 'Tic Tac Toe',
      enabled: true,
      rankingEnabled: true,
      rulesVersion: 1,
    },
  });
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
