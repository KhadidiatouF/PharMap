import { NgOptimizedImage } from '@angular/common';
import { Component, ViewEncapsulation, afterNextRender, inject, signal } from '@angular/core';
import { DesignKit } from '../../contexts/design-kit';

interface Person {
  image: string;
  alt: string;
  title: string;
  text: string;
}

interface Fact {
  label: string;
  text: string;
}

interface Faq {
  question: string;
  answer: string;
}

/**
 * Page d'accueil publique (PUB-02), construite avec le skill design-taste-frontend :
 * classes et tokens du kit (public/assets), dont les scripts sont chargés après le rendu.
 */
@Component({
  selector: 'app-home',
  imports: [NgOptimizedImage],
  templateUrl: './home.html',
  styleUrl: './home.css',
  // Le CSS de la page complète celui du kit (visuels de l'application) : il doit être global.
  encapsulation: ViewEncapsulation.None,
  host: { style: 'display: contents' },
})
export class Home {
  protected readonly year = new Date().getFullYear();
  /** Scène du héros : jour (par défaut) ou nuit, comme l'interrupteur de Sunu Syndic. */
  protected readonly night = signal(false);
  protected readonly images = {
    street: '/images/hero-rue-dakar.webp',
    pharmacist: '/images/pharmacie-de-garde-nuit.webp',
    cross: '/images/croix-garde.webp',
  };

  protected readonly people: readonly Person[] = [
    {
      image: '/images/personne-ancien.webp',
      alt: 'Un homme âgé en boubou blanc regarde la carte des pharmacies sur son téléphone',
      title: 'Trouver la pharmacie la plus proche',
      text: 'Votre position suffit : PharMaps trie les officines par distance et montre le chemin.',
    },
    {
      image: '/images/personne-mere-enfant.webp',
      alt: 'Une mère en robe wax tient la main de son petit garçon dans une rue de Dakar',
      title: 'Une pharmacie de garde pour un enfant malade',
      text: 'Les pharmacies de garde de la nuit, du dimanche et des jours fériés, dans votre commune.',
    },
    {
      image: '/images/personne-pharmacienne.webp',
      alt: 'Une pharmacienne en blouse blanche attend sur le seuil de son officine',
      title: 'Vérifier le médicament',
      text: 'Les pharmacies déclarent leur stock : vous savez avant de partir si elles l’ont.',
    },
  ];

  protected readonly facts: readonly Fact[] = [
    { label: 'Ouvert maintenant :', text: 'les horaires du jour de chaque officine.' },
    { label: 'De garde :', text: 'les nuits, dimanches et jours fériés.' },
    { label: 'Médicament :', text: 'le stock déclaré par la pharmacie.' },
  ];

  protected readonly faqs: readonly Faq[] = [
    {
      question: 'Le stock affiché est-il garanti ?',
      answer:
        'Non. Il est déclaré par la pharmacie et peut changer dans la journée. Pour un traitement urgent, appelez l’officine avant de vous déplacer.',
    },
    {
      question: 'Pourquoi PharMaps demande ma position ?',
      answer:
        'Pour trier les pharmacies par distance. Sans elle, choisissez votre région, votre commune puis votre quartier.',
    },
    {
      question: 'Faut-il installer une application ?',
      answer:
        'Non. PharMaps s’ouvre dans le navigateur. Ajoutez-le à l’écran d’accueil pour l’ouvrir comme une application.',
    },
    {
      question: 'Quelles pharmacies du Sénégal sont sur la carte ?',
      answer: 'Le Sénégal, organisé par région, commune et quartier.',
    },
    {
      question: 'En cas d’urgence, la pharmacie suffit-elle ?',
      answer: 'Appelez le 15, le SAMU. PharMaps aide à trouver une pharmacie, il ne remplace pas un médecin.',
    },
  ];

  constructor() {
    const kit = inject(DesignKit);
    afterNextRender(() => kit.load());
  }

  protected toggleNight(): void {
    this.night.update((value) => !value);
  }
}
