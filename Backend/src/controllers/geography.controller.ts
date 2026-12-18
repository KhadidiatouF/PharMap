import { Controller, Get, Query } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { GeographyService } from '../services/geography.service.js';
import {
  ListCommunesQueryDto,
  ListNeighborhoodsQueryDto,
} from '../validators/geography.validator.js';
import {
  CommuneResponse,
  NeighborhoodResponse,
  RegionResponse,
} from './responses/geography.response.js';

/**
 * Référentiels géographiques publics (PUB-01, RG-18).
 * S : HTTP uniquement — lit les paramètres validés, appelle le service, mappe la réponse.
 */
@ApiTags('Référentiels')
@Controller()
export class GeographyController {
  constructor(private readonly geography: GeographyService) {}

  @Get('regions')
  @ApiOkResponse({ type: [RegionResponse] })
  async regions(): Promise<RegionResponse[]> {
    const regions = await this.geography.listRegions();
    return regions.map((r) => RegionResponse.from(r));
  }

  @Get('communes')
  @ApiOkResponse({ type: [CommuneResponse] })
  async communes(
    @Query() query: ListCommunesQueryDto,
  ): Promise<CommuneResponse[]> {
    const communes = await this.geography.listCommunes(query.region);
    return communes.map((c) => CommuneResponse.from(c));
  }

  @Get('neighborhoods')
  @ApiOkResponse({ type: [NeighborhoodResponse] })
  async neighborhoods(
    @Query() query: ListNeighborhoodsQueryDto,
  ): Promise<NeighborhoodResponse[]> {
    const neighborhoods = await this.geography.listNeighborhoods(
      query.commune_id,
    );
    return neighborhoods.map((n) => NeighborhoodResponse.from(n));
  }
}
