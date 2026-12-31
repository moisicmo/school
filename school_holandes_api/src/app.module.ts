import { Module, type DynamicModule, type OnModuleInit, Inject } from '@nestjs/common'
import { APP_GUARD } from '@nestjs/core'
import { JwtModule } from '@nestjs/jwt'
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler'
import { AuthController } from './auth/auth.controller.js'
import { AuthGuard } from './auth/auth.guard.js'
import { AuthService } from './auth/auth.service.js'
import { hashPassword } from './auth/passwords.js'
import { SessionsRepository } from './auth/sessions.repository.js'
import { CONFIG, type Config } from './config.js'
import { Database } from './database/database.js'
import { DevicesController } from './devices/devices.controller.js'
import { DevicesRepository } from './devices/devices.repository.js'
import { GuardiansController } from './guardians/guardians.controller.js'
import { GuardiansService } from './guardians/guardians.service.js'
import { FirebaseSender } from './push/firebase.sender.js'
import { PushSender } from './push/push-sender.js'
import { PushController } from './push/push.controller.js'
import { SimulatedSender } from './push/simulated.sender.js'
import { UsersController } from './users/users.controller.js'
import { UsersRepository } from './users/users.repository.js'
import { UsersService } from './users/users.service.js'

@Module({})
export class AppModule implements OnModuleInit {
  constructor(
    private readonly users: UsersRepository,
    @Inject(CONFIG) private readonly config: Config,
  ) {}

  static register(config: Config): DynamicModule {
    return {
      module: AppModule,
      imports: [JwtModule.register({ secret: config.jwtSecret }), ThrottlerModule.forRoot([{ limit: 120, ttl: 60_000 }])],
      controllers: [AuthController, UsersController, GuardiansController, DevicesController, PushController],
      providers: [
        { provide: CONFIG, useValue: config },
        {
          provide: PushSender,
          useFactory: () => (config.firebaseServiceAccount ? new FirebaseSender(config.firebaseServiceAccount) : new SimulatedSender()),
        },
        { provide: APP_GUARD, useClass: ThrottlerGuard },
        { provide: APP_GUARD, useClass: AuthGuard },
        Database,
        UsersRepository,
        UsersService,
        SessionsRepository,
        AuthService,
        GuardiansService,
        DevicesRepository,
      ],
    }
  }

  async onModuleInit() {
    if ((await this.users.count()) > 0) return
    const { username, email, password } = this.config.admin
    await this.users.insert({ username, email, fullName: 'Administrativo', roles: ['ADMINISTRATIVO'], passwordHash: await hashPassword(password), state: 'ACTIVO' })
  }
}
