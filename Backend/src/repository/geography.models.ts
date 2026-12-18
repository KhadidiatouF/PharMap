/**
 * Modèles Géographie manipulés par les services.
 * Types purs : ils ne dépendent ni de Prisma, ni de NestJS, ni du HTTP.
 */

export interface GeoPoint {
  lat: number;
  lng: number;
}

export interface Region {
  id: string;
  countryCode: string;
  name: string;
  slug: string;
}

export interface Commune {
  id: string;
  regionId: string;
  name: string;
  slug: string;
}

export interface Neighborhood {
  id: string;
  communeId: string;
  name: string;
  /** Point utilisé quand l'utilisateur refuse le GPS (RG-18). */
  center: GeoPoint;
}
