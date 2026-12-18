import { Observable } from 'rxjs';
import { Commune, Neighborhood, Region } from './geography.models';

/**
 * Abstraction d'accès aux référentiels géographiques.
 * - D : composants et stores injectent cette classe, jamais HttpClient.
 * - I : lecture seule ; l'écriture (back-office) aura sa propre abstraction.
 * - L : l'implémentation HTTP, une version en cache ou un faux pour les tests
 *   sont interchangeables.
 */
export abstract class GeographyRepository {
  abstract regions(): Observable<Region[]>;
  abstract communes(regionSlug?: string): Observable<Commune[]>;
  abstract neighborhoods(communeId: string): Observable<Neighborhood[]>;
}
