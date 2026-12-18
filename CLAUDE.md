# PharMaps

Plateforme de localisation des pharmacies (Sénégal) : web + PWA.

- `Backend/` : API NestJS 12 + Prisma 7 + PostgreSQL/PostGIS (voir `Backend/AGENTS.md`).
- `FrontEnd/` : Angular 22 + Tailwind 4, SSR et PWA (voir `FrontEnd/CLAUDE.md`).
- `docker/` : configuration nginx (`docker/nginx/default.conf`), SeaweedFS, init PostgreSQL.
- `docker-compose.yml` (projet `pharmaps` dans Docker Desktop) : `docker compose up -d --build` lance tout (base, Redis, S3, migrations + seed via le service `migrate`, API, front, nginx) sur http://localhost:8080 ; `docker compose up -d db redis s3` pour les données seules.

**Le principe SOLID est obligatoire dans tout le code** : règles et structure dans `docs/ARCHITECTURE.md`, fichiers de référence `geography.*` dans les deux projets.

Node 22.22+ requis (`.nvmrc` dans chaque projet : `nvm use`).
