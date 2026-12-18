import { Provider } from '@angular/core';
import { GeographyRepository } from './geography.repository';
import { HttpGeographyRepository } from './http-geography.repository';

/**
 * Point unique où l'on choisit l'implémentation (O : changer de source de
 * données ne modifie aucun composant).
 */
export function provideGeography(): Provider[] {
  return [{ provide: GeographyRepository, useClass: HttpGeographyRepository }];
}
