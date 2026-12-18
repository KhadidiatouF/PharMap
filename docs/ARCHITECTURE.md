# Architecture PharMaps — règles SOLID

Tout le code de PharMaps (backend NestJS et frontend Angular) respecte les principes SOLID. Ce document dit **comment** ils s'appliquent ici. Les fichiers `geography.*` servent de référence à copier pour chaque nouvelle fonctionnalité :

- Backend : `controllers/geography.controller.ts`, `services/geography.service.ts`, `repository/geography.repository.ts` et `repository/prisma-geography.repository.ts`, `validators/geography.validator.ts`, `routes/geography.module.ts`
- Frontend : `src/api/geography.*` et `src/pages/home/`

Une revue de code refuse un changement qui enfreint une règle « obligatoire » ci-dessous.

## Les cinq principes appliqués à PharMaps

| Principe | Règle obligatoire | Exemple de référence |
| --- | --- | --- |
| **S** — Responsabilité unique | Un fichier = un rôle. Contrôleur : HTTP uniquement. Service : règles métier. Repository : requêtes. Composant Angular : affichage. | `controllers/geography.controller.ts` mappe les réponses, `services/geography.service.ts` lève le 404, `repository/prisma-geography.repository.ts` fait le SQL. |
| **O** — Ouvert / fermé | On ajoute un comportement en ajoutant une implémentation, pas en modifiant le service ou les composants. | Remplacer Prisma par un cache se fait dans `routes/geography.module.ts` (ou `api/geography.providers.ts` côté front) uniquement. |
| **L** — Substitution de Liskov | Toute implémentation d'un contrat respecte ce qui est documenté (tri, `null` ou exception, unités). | `InMemoryGeographyRepository` (test) remplace `PrismaGeographyRepository` sans changer le service. |
| **I** — Ségrégation des interfaces | Contrats petits et ciblés : lecture et écriture séparées. Un client ne dépend pas de méthodes qu'il n'utilise pas. | `GeographyRepository` est en lecture seule ; l'écriture du back-office aura `GeographyWriteRepository`. |
| **D** — Inversion des dépendances | Services et composants dépendent d'abstractions (classes abstraites servant de jeton d'injection), jamais de Prisma, `HttpClient` ou `environment` directement. | `GeographyService` reçoit `GeographyRepository` ; `HttpGeographyRepository` reçoit `API_BASE_URL`. |

## Backend (NestJS) — structure de `src/`

```
src/
  auth/            authentification JWT, guards, politiques d'accès (@nestjs/authentication)
  config/          configuration transverse (Swagger, options d'environnement)
  controllers/     un contrôleur par domaine : HTTP uniquement
    responses/     formats de réponse publics (…Response, documentés dans Swagger)
  enums/           énumérations partagées (codes d'erreur, rôles, statuts…)
  middlewares/     middlewares, filtres d'exception, intercepteurs
  repository/      contrats abstraits (…Repository), implémentations Prisma, PrismaService
  routes/          modules Nest : branchent contrôleur + service + implémentation du repository
                   (app.module.ts = module racine qui importe tous les autres)
  services/        règles métier (+ tests unitaires *.spec.ts)
  validators/      DTO de requête validés par class-validator, mise en forme des erreurs
  generated/       client Prisma généré (non versionné, ne pas modifier)
  index.ts         démarrage de l'application
```

NestJS déclare les routes dans les contrôleurs (`@Get`, `@Post`) : le dossier `routes/` contient les modules qui les enregistrent, un par domaine.

Règles obligatoires :

1. **Sens des dépendances** : `controllers → services → repository (contrat abstrait) ← implémentation Prisma`. Les modèles et contrats de `repository/` n'importent ni NestJS ni Prisma.
2. **Prisma uniquement dans `repository/`.** Un service ou un contrôleur n'injecte jamais `PrismaService`.
3. **Jamais de ligne de base de données dans une réponse** : l'implémentation du repository convertit en modèle, le contrôleur convertit en `…Response`.
4. **Un DTO par cas d'usage** dans `validators/` (`ListCommunesQueryDto`…), validé par `class-validator`.
5. **Erreurs** : les services lèvent des exceptions Nest avec un code de `enums/error-code.enum.ts` (`new NotFoundException({ code: ErrorCode.CommuneNotFound, message })`). Le filtre de `middlewares/` produit `{ "error": { "code", "message", "fields" } }`.
6. **Un module par domaine dans `routes/`**, sans `@Global()`. Pour lire les données d'un autre domaine, on passe par son service exporté ou par un contrat dédié, jamais par ses tables directement.
7. **Tests** : chaque service a un test unitaire avec une implémentation en mémoire de son repository (sans base de données).
8. **PostGIS** : colonnes `Unsupported("geography(...)")` dans Prisma ; lecture et écriture en SQL paramétré (`$queryRaw` avec gabarit), jamais par concaténation.

Conventions d'API : préfixe `/api/v1` ; paramètres de requête en `snake_case` (comme le cahier des charges : `commune_id`, `open_now`) ; corps JSON en `camelCase`.

## Frontend (Angular) — structure de `src/`

```
src/
  api/             API_BASE_URL, modèles, repositories abstraits + implémentations HTTP, provide…()
  assets/          fichiers statiques importés par le code (images, polices…)
  components/      composants d'affichage réutilisables : entrées / sorties uniquement
  contexts/        état partagé de l'application (services à signals : position, utilisateur…)
  pages/<page>/    composants routés, chargés à la demande (lazy loading)
  utils/           fonctions pures (formatage de distance, d'horaires…)
  environments/    configuration par environnement (exigée par Angular)
  app.ts, app.html, app.css         composant racine (<router-outlet />)
  app.config.ts, app.routes.ts      providers et routes ; versions *.server.ts pour le rendu serveur
  main.ts, index.css, index.html    point d'entrée, styles globaux (Tailwind), page HTML
  server.ts, main.server.ts         serveur SSR (exigés par Angular SSR)
```

Règles obligatoires :

1. Pages, composants et contexts injectent l'**abstraction** (`GeographyRepository`), jamais `HttpClient`.
2. Les URL de l'API n'apparaissent que dans les implémentations `Http…Repository` de `api/`, construites à partir de `API_BASE_URL`.
3. Chaque domaine expose une fonction `provide…()` dans `api/`, appelée dans `app.config.ts` : c'est le seul endroit où l'on choisit l'implémentation.
4. `components/` : aucune dépendance injectée (entrées / sorties seulement) ; la logique est dans les pages ou les contexts.
5. `utils/` : fonctions pures, sans Angular, testées unitairement.
6. Côté serveur (SSR), `API_BASE_URL` pointe vers l'API interne (`API_INTERNAL_URL`) ; côté navigateur, vers `/api/v1` derrière nginx.

## Checklist d'une nouvelle fonctionnalité

- [ ] Contrat abstrait dans `repository/` (backend) et dans `api/` (frontend), documenté.
- [ ] Implémentation Prisma dans `repository/` ; implémentation `Http…Repository` dans `api/`.
- [ ] Liaison dans le module de `routes/` et dans `provide…()` côté Angular, nulle part ailleurs.
- [ ] Contrôleur fin dans `controllers/`, DTO de requête dans `validators/`, réponse dans `controllers/responses/`, codes d'erreur dans `enums/`.
- [ ] Test unitaire du service avec un faux en mémoire ; test du repository HTTP avec `HttpTestingController`.
- [ ] `npm run lint`, `npm test` et `npm run build` passent dans les deux projets.

## Infrastructure

| Service | Rôle | Port local |
| --- | --- | --- |
| `proxy` (nginx, `docker/nginx/default.conf`) | Point d'entrée : `/api` vers l'API, `/` vers le front SSR ; cache, compression, en-têtes de sécurité, limitation de débit | 8080 |
| `api` | NestJS | 3100 |
| `web` | Angular SSR | 4100 (4300 avec `npm start`) |
| `db` | PostgreSQL 16 + PostGIS | 5440 |
| `redis` | Cache et files BullMQ | 6379 |
| `s3` | SeaweedFS, stockage compatible S3 (développement) | 9000 |
