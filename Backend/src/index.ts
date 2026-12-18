import { NestFactory } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import type { NestExpressApplication } from '@nestjs/platform-express';
import cookieParser from 'cookie-parser';
import helmet from 'helmet';
import { setupSwagger } from './config/swagger.config.js';
import { AppModule } from './routes/app.module.js';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  const config = app.get(ConfigService);

  // Derrière nginx : l'IP réelle du client vient de X-Forwarded-For (limitation de débit)
  app.set('trust proxy', 1);

  app.use(helmet());
  app.use(cookieParser());
  app.enableCors({
    origin: config
      .get<string>('CORS_ORIGINS', 'http://localhost:4300')
      .split(','),
    credentials: true, // cookie HttpOnly du jeton de rafraîchissement
  });

  app.setGlobalPrefix('api/v1');
  // Validation et format d'erreur : providers APP_PIPE / APP_FILTER dans routes/app.module.ts
  app.enableShutdownHooks();

  setupSwagger(app);

  await app.listen(config.get<number>('PORT', 3000));
}
await bootstrap();
