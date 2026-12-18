import { mergeApplicationConfig, ApplicationConfig } from '@angular/core';
import { provideServerRendering, withRoutes } from '@angular/ssr';
import { appConfig } from './app.config';
import { serverRoutes } from './app.routes.server';
import { API_BASE_URL } from './api/api.config';

const serverConfig: ApplicationConfig = {
  providers: [
    provideServerRendering(withRoutes(serverRoutes)),
    // Pendant le rendu serveur, l'API est jointe directement sur le réseau Docker
    // (le navigateur, lui, passe par nginx avec l'URL relative /api/v1).
    {
      provide: API_BASE_URL,
      useFactory: () => process.env['API_INTERNAL_URL'] ?? 'http://localhost:3100/api/v1',
    },
  ],
};

export const config = mergeApplicationConfig(appConfig, serverConfig);
