import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { firstValueFrom } from 'rxjs';
import { API_BASE_URL } from './api.config';
import { GeographyRepository } from './geography.repository';
import { provideGeography } from './geography.providers';

describe('HttpGeographyRepository', () => {
  let repo: GeographyRepository;
  let http: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [
        provideHttpClient(),
        provideHttpClientTesting(),
        provideGeography(),
        { provide: API_BASE_URL, useValue: 'https://api.test/api/v1' },
      ],
    });
    repo = TestBed.inject(GeographyRepository);
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => http.verify());

  it('filtre les communes par région', async () => {
    const result = firstValueFrom(repo.communes('dakar'));
    http.expectOne('https://api.test/api/v1/communes?region=dakar').flush([]);
    expect(await result).toEqual([]);
  });

  it('demande les quartiers d’une commune', async () => {
    const result = firstValueFrom(repo.neighborhoods('c1'));
    http.expectOne('https://api.test/api/v1/neighborhoods?commune_id=c1').flush([]);
    expect(await result).toEqual([]);
  });
});
