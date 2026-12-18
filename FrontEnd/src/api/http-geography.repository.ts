import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { API_BASE_URL } from './api.config';
import { Commune, Neighborhood, Region } from './geography.models';
import { GeographyRepository } from './geography.repository';

/** Implémentation HTTP : seul fichier de la fonctionnalité qui connaît les URL de l'API. */
@Injectable()
export class HttpGeographyRepository extends GeographyRepository {
  private readonly http = inject(HttpClient);
  private readonly baseUrl = inject(API_BASE_URL);

  regions(): Observable<Region[]> {
    return this.http.get<Region[]>(`${this.baseUrl}/regions`);
  }

  communes(regionSlug?: string): Observable<Commune[]> {
    const params = regionSlug ? new HttpParams().set('region', regionSlug) : undefined;
    return this.http.get<Commune[]>(`${this.baseUrl}/communes`, { params });
  }

  neighborhoods(communeId: string): Observable<Neighborhood[]> {
    const params = new HttpParams().set('commune_id', communeId);
    return this.http.get<Neighborhood[]>(`${this.baseUrl}/neighborhoods`, { params });
  }
}
