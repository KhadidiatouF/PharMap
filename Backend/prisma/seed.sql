-- Données de DÉVELOPPEMENT uniquement (coordonnées approximatives).
-- Relançable sans doublons : npm run db:seed

INSERT INTO regions (name, slug) VALUES ('Dakar', 'dakar')
ON CONFLICT (slug) DO NOTHING;

INSERT INTO communes (region_id, name, slug)
SELECT r.id, c.name, c.slug
FROM regions r,
     (VALUES ('Dakar-Plateau', 'dakar-plateau'),
             ('Médina', 'medina'),
             ('Mermoz-Sacré-Cœur', 'mermoz-sacre-coeur'),
             ('Sicap-Liberté', 'sicap-liberte'),
             ('Grand Yoff', 'grand-yoff'),
             ('Parcelles Assainies', 'parcelles-assainies')) AS c(name, slug)
WHERE r.slug = 'dakar'
ON CONFLICT (slug) DO NOTHING;

INSERT INTO neighborhoods (commune_id, name, center)
SELECT c.id, n.name, ST_SetSRID(ST_MakePoint(n.lng, n.lat), 4326)::geography
FROM (VALUES ('dakar-plateau', 'Plateau', -17.4377, 14.6681),
             ('medina', 'Médina', -17.4520, 14.6800),
             ('mermoz-sacre-coeur', 'Sacré-Cœur', -17.4680, 14.7180),
             ('sicap-liberte', 'Liberté 6', -17.4640, 14.7280),
             ('grand-yoff', 'Grand Yoff', -17.4550, 14.7350),
             ('parcelles-assainies', 'Unité 15', -17.4420, 14.7630)) AS n(commune_slug, name, lng, lat)
JOIN communes c ON c.slug = n.commune_slug
WHERE NOT EXISTS (
  SELECT 1 FROM neighborhoods x WHERE x.commune_id = c.id AND x.name = n.name
);
