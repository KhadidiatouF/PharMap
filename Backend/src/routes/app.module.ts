import { Module, ValidationPipe } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { APP_FILTER, APP_GUARD, APP_PIPE } from '@nestjs/core';
import { BullModule } from '@nestjs/bullmq';
import { ScheduleModule } from '@nestjs/schedule';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { HttpExceptionFilter } from '../middlewares/http-exception.filter.js';
import { validationExceptionFactory } from '../validators/validation-exception.factory.js';
import { HealthModule } from './health.module.js';
import { GeographyModule } from './geography.module.js';

@Module({
  imports: [
    // ---- Infrastructure ----
    ConfigModule.forRoot({ isGlobal: true }),

    // Redis : files de tâches BullMQ (notifications, imports CSV, statistiques)
    BullModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: { url: config.getOrThrow<string>('REDIS_URL') },
      }),
    }),

    // Tâches planifiées (fraîcheur, agrégats de nuit, rappels)
    ScheduleModule.forRoot(),

    // Limitation de débit globale : 60 requêtes / minute / IP
    ThrottlerModule.forRoot([{ ttl: 60_000, limit: 60 }]),

    HealthModule,

    // ---- Routes métier (un module par domaine dans src/routes) ----
    GeographyModule,
  ],
  providers: [
    { provide: APP_GUARD, useClass: ThrottlerGuard },
    // Format d'erreur unique { error: { code, message, fields } } (section 10)
    { provide: APP_FILTER, useClass: HttpExceptionFilter },
    {
      provide: APP_PIPE,
      useValue: new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
        exceptionFactory: validationExceptionFactory,
      }),
    },
  ],
})
export class AppModule {}
