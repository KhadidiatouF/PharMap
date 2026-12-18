import { DOCUMENT, Service, inject } from '@angular/core';

/** Scripts du kit design-taste-frontend (public/assets), dans l'ordre où le kit les attend. */
const KIT_SCRIPTS: readonly string[] = [
  'assets/system.js',
  'assets/motion/motion.js',
  'assets/layout/layout.js',
];

/**
 * Charge une seule fois les scripts du kit (navigation mobile, survols, boucles des fragments,
 * entrée du héros, moments). Appelé après le premier rendu côté navigateur, pour que le kit
 * travaille sur le DOM déjà hydraté par Angular et non avant.
 */
@Service()
export class DesignKit {
  private readonly document = inject(DOCUMENT);
  private loaded = false;

  load(): void {
    if (this.loaded) return;
    this.loaded = true;
    for (const src of KIT_SCRIPTS) {
      const script = this.document.createElement('script');
      script.type = 'module';
      script.src = src;
      this.document.body.appendChild(script);
    }
  }
}
