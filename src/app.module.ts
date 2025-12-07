import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AuthModule } from './auth/auth.module';
import { UsersModule } from './users/users.module';
import { TasksModule } from './tasks/tasks.module';

@Module({
  imports: [
    // Global environment configuration - loads .env from project root
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),

    // TypeORM configuration for Neon PostgreSQL (cloud database)
    // Using DATABASE_URL connection string from .env
    // Note: synchronize: true is enabled for development/assignment purposes only
    // In production, use migrations instead
    TypeOrmModule.forRoot({
      type: 'postgres',
      url: process.env.DATABASE_URL, // Neon PostgreSQL connection string
      autoLoadEntities: true, // Automatically load all entities
      synchronize: true, // Auto-sync schema (dev/assignment only)
      ssl: {
        rejectUnauthorized: false, // Required for Neon SSL connection
      },
      logging: process.env.NODE_ENV === 'development',
    }),

    // Feature modules
    AuthModule,
    UsersModule,
    TasksModule,
  ],
  controllers: [],
  providers: [],
})
export class AppModule {}
