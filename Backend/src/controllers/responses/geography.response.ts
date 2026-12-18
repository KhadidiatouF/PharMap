import { ApiProperty } from '@nestjs/swagger';
import {
  Commune,
  Neighborhood,
  Region,
} from '../../repository/geography.models.js';

/**
 * Contrat public des réponses de l'API (documenté dans Swagger).
 * Découplé des modèles internes et de la base : un champ ajouté en base
 * ne sort jamais par accident.
 */

export class RegionResponse {
  @ApiProperty() id: string;
  @ApiProperty({ example: 'SN' }) countryCode: string;
  @ApiProperty({ example: 'Dakar' }) name: string;
  @ApiProperty({ example: 'dakar' }) slug: string;

  static from(r: Region): RegionResponse {
    return Object.assign(new RegionResponse(), {
      id: r.id,
      countryCode: r.countryCode,
      name: r.name,
      slug: r.slug,
    });
  }
}

export class CommuneResponse {
  @ApiProperty() id: string;
  @ApiProperty() regionId: string;
  @ApiProperty({ example: 'Grand Yoff' }) name: string;
  @ApiProperty({ example: 'grand-yoff' }) slug: string;

  static from(c: Commune): CommuneResponse {
    return Object.assign(new CommuneResponse(), {
      id: c.id,
      regionId: c.regionId,
      name: c.name,
      slug: c.slug,
    });
  }
}

export class GeoPointResponse {
  @ApiProperty({ example: 14.735 }) lat: number;
  @ApiProperty({ example: -17.455 }) lng: number;
}

export class NeighborhoodResponse {
  @ApiProperty() id: string;
  @ApiProperty() communeId: string;
  @ApiProperty({ example: 'Liberté 6' }) name: string;
  @ApiProperty({ type: GeoPointResponse }) center: GeoPointResponse;

  static from(n: Neighborhood): NeighborhoodResponse {
    return Object.assign(new NeighborhoodResponse(), {
      id: n.id,
      communeId: n.communeId,
      name: n.name,
      center: { lat: n.center.lat, lng: n.center.lng },
    });
  }
}
