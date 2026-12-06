import { Controller, Get, Post, Body, Param } from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';
import { AchievementService } from './achievement.service';
import { IsString } from 'class-validator';

class UnlockAchievementDto {
  @IsString() userId: string;
  @IsString() achievementId: string;
}

@ApiTags('achievements')
@Controller('achievements')
export class AchievementController {
  constructor(private readonly achievementService: AchievementService) {}

  @Get()
  @ApiOperation({ summary: 'Get all achievements' })
  getAllAchievements() {
    return this.achievementService.getAllAchievements();
  }

  @Get('user/:userId')
  @ApiOperation({ summary: 'Get user achievements' })
  async getUserAchievements(@Param('userId') userId: string) {
    return this.achievementService.getUserAchievements(userId);
  }

  @Post('unlock')
  @ApiOperation({ summary: 'Unlock an achievement for user' })
  async unlockAchievement(@Body() dto: UnlockAchievementDto) {
    return this.achievementService.unlockAchievement(dto.userId, dto.achievementId);
  }
}
