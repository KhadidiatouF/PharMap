import { Commune, Neighborhood, Region } from './geography.models.js';

/**
 * Contrat d'accès aux données géographiques.
 *
 * - D (inversion des dépendances) : les services dépendent de cette abstraction,
 *   jamais de Prisma. La classe abstraite sert aussi de jeton d'injection Nest.
 * - I (ségrégation des interfaces) : lecture seule. L'écriture (back-office)
 *   aura son propre contrat `GeographyWriteRepository`.
 * - L (substitution de Liskov) : toute implémentation (Prisma, mémoire pour les
 *   tests, cache) respecte ce contrat, y compris le tri par nom.
 */
export abstract class GeographyRepository {
  /** Toutes les régions, triées par nom. */
  abstract findRegions(): Promise<Region[]>;

  /** Communes triées par nom, filtrées par région (slug) si fourni. */
  abstract findCommunes(filter?: { regionSlug?: string }): Promise<Commune[]>;

  /** Une commune par identifiant, ou `null` si elle n'existe pas. */
  abstract findCommuneById(id: string): Promise<Commune | null>;

  /** Quartiers d'une commune, triés par nom. */
  abstract findNeighborhoodsByCommune(
    communeId: string,
  ): Promise<Neighborhood[]>;
}
