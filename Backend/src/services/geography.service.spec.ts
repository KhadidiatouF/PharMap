import { NotFoundException } from '@nestjs/common';
import {
  Commune,
  Neighborhood,
  Region,
} from '../repository/geography.models.js';
import { GeographyRepository } from '../repository/geography.repository.js';
import { GeographyService } from './geography.service.js';

/**
 * L : une implémentation en mémoire remplace Prisma sans que le service le sache.
 * Le test n'a besoin ni de base de données ni de NestJS.
 */
class InMemoryGeographyRepository extends GeographyRepository {
  constructor(
    private readonly regions: Region[],
    private readonly communes: Commune[],
    private readonly neighborhoods: Neighborhood[],
  ) {
    super();
  }

  async findRegions() {
    return [...this.regions].sort((a, b) => a.name.localeCompare(b.name));
  }

  async findCommunes(filter: { regionSlug?: string } = {}) {
    const region = this.regions.find((r) => r.slug === filter.regionSlug);
    return this.communes
      .filter((c) => !filter.regionSlug || c.regionId === region?.id)
      .sort((a, b) => a.name.localeCompare(b.name));
  }

  async findCommuneById(id: string) {
    return this.communes.find((c) => c.id === id) ?? null;
  }

  async findNeighborhoodsByCommune(communeId: string) {
    return this.neighborhoods
      .filter((n) => n.communeId === communeId)
      .sort((a, b) => a.name.localeCompare(b.name));
  }
}

describe('GeographyService', () => {
  const dakar: Region = {
    id: 'r1',
    countryCode: 'SN',
    name: 'Dakar',
    slug: 'dakar',
  };
  const thies: Region = {
    id: 'r2',
    countryCode: 'SN',
    name: 'Thiès',
    slug: 'thies',
  };
  const grandYoff: Commune = {
    id: 'c1',
    regionId: 'r1',
    name: 'Grand Yoff',
    slug: 'grand-yoff',
  };
  const mbour: Commune = {
    id: 'c2',
    regionId: 'r2',
    name: 'Mbour',
    slug: 'mbour',
  };
  const quartier: Neighborhood = {
    id: 'n1',
    communeId: 'c1',
    name: 'Grand Yoff',
    center: { lat: 14.735, lng: -17.455 },
  };

  const service = new GeographyService(
    new InMemoryGeographyRepository(
      [thies, dakar],
      [mbour, grandYoff],
      [quartier],
    ),
  );

  it('liste les régions triées par nom', async () => {
    expect((await service.listRegions()).map((r) => r.slug)).toEqual([
      'dakar',
      'thies',
    ]);
  });

  it('filtre les communes par région', async () => {
    expect(await service.listCommunes('dakar')).toEqual([grandYoff]);
  });

  it('liste les quartiers d’une commune existante', async () => {
    expect(await service.listNeighborhoods('c1')).toEqual([quartier]);
  });

  it('répond 404 pour une commune inconnue', async () => {
    await expect(service.listNeighborhoods('inconnue')).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });
});
