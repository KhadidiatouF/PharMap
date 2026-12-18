import { Module } from '@nestjs/common';
import { PrismaService } from './prisma.service.js';

/**
 * Module d'infrastructure. Volontairement non global : chaque module qui
 * accède à la base l'importe, ce qui rend ses dépendances explicites.
 * Seules les implémentations de `repository/` injectent PrismaService.
 */
@Module({
  providers: [PrismaService],
  exports: [PrismaService],
})
export class PrismaModule {}
