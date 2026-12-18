/** Modèles côté front, alignés sur les réponses de /api/v1 (référentiels). */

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
  center: GeoPoint;
}
