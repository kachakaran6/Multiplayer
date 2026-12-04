import { Module } from '@nestjs/common';
import { JoinFallbackController, RoomsController } from './rooms.controller';
import { RoomsService } from './rooms.service';

@Module({
  controllers: [RoomsController, JoinFallbackController],
  providers: [RoomsService],
  exports: [RoomsService],
})
export class RoomsModule {}
