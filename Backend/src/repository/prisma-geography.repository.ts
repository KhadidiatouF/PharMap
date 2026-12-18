import { Injectable } from '@nestjs/common';
import { PrismaService } from './prisma.service.js';
import { Commune, Neighborhood, Region } from './geography.models.js';
import { GeographyRepository } from './geography.repository.js';

interface NeighborhoodRow {
  id: string;
  commune_id: string;
  name: string;
  lat: number;
  lng: number;
}

/**
 * Implémentation Prisma de GeographyRepository.
 * Avec prisma.service.ts, seul code qui connaît Prisma et PostGIS ; il convertit les
 * lignes de la base en modèles du domaine (aucune ligne brute ne sort d'ici).
 */
@Injectable()
export class PrismaGeographyRepository extends GeographyRepository {
  constructor(private readonly prisma: PrismaService) {
    super();
  }

  async findRegions(): Promise<Region[]> {
    const rows = await this.prisma.region.findMany({
      orderBy: { name: 'asc' },
    });
    return rows.map(({ id, countryCode, name, slug }) => ({
      id,
      countryCode,
      name,
      slug,
    }));
  }

  async findCommunes(filter: { regionSlug?: string } = {}): Promise<Commune[]> {
    const rows = await this.prisma.commune.findMany({
      where: filter.regionSlug
        ? { region: { slug: filter.regionSlug } }
        : undefined,
      select: { id: true, regionId: true, name: true, slug: true },
      orderBy: { name: 'asc' },
    });
    return rows;
  }

  findCommuneById(id: string): Promise<Commune | null> {
    return this.prisma.commune.findUnique({
      where: { id },
      select: { id: true, regionId: true, name: true, slug: true },
    });
  }

  async findNeighborhoodsByCommune(communeId: string): Promise<Neighborhood[]> {
    // Prisma ne lit pas les colonnes PostGIS : SQL paramétré (pas d'injection possible).
    const rows = await this.prisma.$queryRaw<NeighborhoodRow[]>`
      SELECT id, commune_id, name,
             ST_Y(center::geometry) AS lat,
             ST_X(center::geometry) AS lng
      FROM neighborhoods
      WHERE commune_id = ${communeId}::uuid
      ORDER BY name ASC`;
    return rows.map((r) => ({
      id: r.id,
      communeId: r.commune_id,
      name: r.name,
      center: { lat: Number(r.lat), lng: Number(r.lng) },
    }));
  }
}
