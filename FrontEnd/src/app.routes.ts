import { Routes } from '@angular/router';

/** Chaque page de src/pages est chargée à la demande (lazy loading). */
export const routes: Routes = [
  { path: '', loadComponent: () => import('./pages/home/home').then((m) => m.Home) },
  { path: '**', redirectTo: '' },
];
