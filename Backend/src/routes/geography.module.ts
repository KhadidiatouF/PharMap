import { Module } from '@nestjs/common';
import { GeographyController } from '../controllers/geography.controller.js';
import { GeographyRepository } from '../repository/geography.repository.js';
import { PrismaGeographyRepository } from '../repository/prisma-geography.repository.js';
import { PrismaModule } from '../repository/prisma.module.js';
import { GeographyService } from '../services/geography.service.js';

/**
 * Routes /regions, /communes, /neighborhoods.
 * Branche le contrôleur, le service et l'implémentation du repository.
 */
@Module({
  imports: [PrismaModule],
  controllers: [GeographyController],
  providers: [
    GeographyService,
    // D : seul endroit où l'on choisit l'implémentation du repository.
    // O : passer à une version en cache ne touche ni le service ni le contrôleur.
    { provide: GeographyRepository, useClass: PrismaGeographyRepository },
  ],
  exports: [GeographyService],
})
export class GeographyModule {}
