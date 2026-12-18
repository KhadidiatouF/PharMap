import { InjectionToken } from '@angular/core';
import { environment } from '../environments/environment';

/**
 * URL de base de l'API.
 * D : les repositories reçoivent cette valeur par injection au lieu de lire
 * `environment` eux-mêmes ; les tests la remplacent sans toucher au code.
 */
export const API_BASE_URL = new InjectionToken<string>('API_BASE_URL', {
  providedIn: 'root',
  factory: () => environment.apiUrl,
});
