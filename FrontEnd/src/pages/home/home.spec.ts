import { TestBed } from '@angular/core/testing';
import { Home } from './home';

describe('Home', () => {
  async function render(): Promise<HTMLElement> {
    const fixture = TestBed.createComponent(Home);
    await fixture.whenStable();
    return fixture.nativeElement as HTMLElement;
  }

  it('nomme la catégorie et le pays dans un seul titre principal', async () => {
    const h1s = (await render()).querySelectorAll('h1');
    expect(h1s.length).toBe(1);
    expect(h1s[0].textContent).toContain('Pharmacies de garde au Sénégal');
  });

  it('garde la même action principale dans la barre, le héros et la clôture', async () => {
    const el = await render();
    const labels = Array.from(el.querySelectorAll('a.btn--primary')).map((a) => a.textContent?.trim());
    expect(labels.length).toBe(3);
    expect(new Set(labels)).toEqual(new Set(['Trouver une pharmacie']));
  });

  it('relie chaque lien du menu à une section de la page', async () => {
    const el = await render();
    const ids = Array.from(el.querySelectorAll('.nav__links a')).map((a) => a.getAttribute('href')?.slice(1));
    for (const id of ids) expect(el.querySelector(`#${id}`)).not.toBeNull();
  });

  it('montre trois personnes avec un texte alternatif', async () => {
    const el = await render();
    const imgs = el.querySelectorAll('#pour-qui img');
    expect(imgs.length).toBe(3);
    imgs.forEach((img) => expect(img.getAttribute('alt')?.length).toBeGreaterThan(10));
  });

  it('affiche les réponses de la FAQ ouvertes', async () => {
    const el = await render();
    expect(el.querySelectorAll('.faq__item p').length).toBe(5);
  });
});
