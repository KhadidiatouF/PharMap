import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString, IsUUID, Matches } from 'class-validator';

/** GET /communes?region=dakar */
export class ListCommunesQueryDto {
  @ApiPropertyOptional({ description: 'Slug de la région', example: 'dakar' })
  @IsOptional()
  @IsString()
  @Matches(/^[a-z0-9-]{1,120}$/)
  region?: string;
}

/** GET /neighborhoods?commune_id=<uuid> */
export class ListNeighborhoodsQueryDto {
  @ApiProperty({ description: 'Identifiant de la commune', format: 'uuid' })
  @IsUUID()
  commune_id: string;
}
