import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';

@Component({
  imports: [RouterOutlet],
  selector: 'app-root',
  styleUrl: './app.css',
  templateUrl: './app.html',
  // Le kit de la page d'accueil attend header, main et footer directement sous body.
  host: { style: 'display: contents' },
})
export class App {}
