import { Injectable, NotFoundException } from '@nestjs/common';
import { ErrorCode } from '../enums/error-code.enum.js';
import {
  Commune,
  Neighborhood,
  Region,
} from '../repository/geography.models.js';
import { GeographyRepository } from '../repository/geography.repository.js';

/**
 * Cas d'usage du domaine Géographie (référentiels publics).
 * S (responsabilité unique) : règles métier uniquement, ni HTTP ni SQL.
 */
@Injectable()
export class GeographyService {
  constructor(private readonly geography: GeographyRepository) {}

  listRegions(): Promise<Region[]> {
    return this.geography.findRegions();
  }

  listCommunes(regionSlug?: string): Promise<Commune[]> {
    return this.geography.findCommunes({ regionSlug });
  }

  async listNeighborhoods(communeId: string): Promise<Neighborhood[]> {
    const commune = await this.geography.findCommuneById(communeId);
    if (!commune) {
      throw new NotFoundException({
        code: ErrorCode.CommuneNotFound,
        message: 'Commune introuvable',
      });
    }
    return this.geography.findNeighborhoodsByCommune(communeId);
  }
}
