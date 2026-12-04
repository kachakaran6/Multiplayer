import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { GuestsController } from './guests.controller';
import { GuestsService } from './guests.service';

@Module({
  imports: [JwtModule.register({})],
  controllers: [GuestsController],
  providers: [GuestsService],
  exports: [GuestsService],
})
export class GuestsModule {}
