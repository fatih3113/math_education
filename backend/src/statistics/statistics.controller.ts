import { Controller, Get, Post, Put, Param, Body, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBody } from '@nestjs/swagger';
import { StatisticsService } from './statistics.service';
import { IsString, IsBoolean, IsNumber, IsOptional } from 'class-validator';

class UpdateStatisticsDto {
  @IsString() operation: string;
  @IsBoolean() isCorrect: boolean;
  @IsNumber() score: number;
}

class UpdateStreakDto {
  @IsNumber() streak: number;
}

class RecordSessionDto {
  @IsString() operation: string;
  @IsNumber() correct: number;
  @IsNumber() wrong: number;
  @IsNumber() score: number;
  @IsNumber() bestCombo: number;
  @IsNumber() @IsOptional() hintsUsed?: number;
}

@ApiTags('statistics')
@Controller('statistics')
export class StatisticsController {
  constructor(private readonly statisticsService: StatisticsService) {}

  @Get(':userId')
  @ApiOperation({ summary: 'Get user statistics' })
  async getUserStatistics(@Param('userId') userId: string) {
    return this.statisticsService.getUserStatistics(userId);
  }

  @Post(':userId/update')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Update user statistics after answering a question' })
  @ApiBody({ type: UpdateStatisticsDto })
  async updateStatistics(
    @Param('userId') userId: string,
    @Body() dto: UpdateStatisticsDto,
  ) {
    await this.statisticsService.updateStatistics(userId, {
      operation: dto.operation,
      isCorrect: dto.isCorrect,
      score: dto.score,
    });
    return { success: true, message: 'Statistics updated successfully' };
  }

  @Post(':userId/session')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Record a completed game session into statistics' })
  @ApiBody({ type: RecordSessionDto })
  async recordSession(
    @Param('userId') userId: string,
    @Body() dto: RecordSessionDto,
  ) {
    await this.statisticsService.recordSession(userId, dto);
    return { success: true, message: 'Session recorded successfully' };
  }

  @Put(':userId/streak')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Update user daily streak' })
  @ApiBody({ type: UpdateStreakDto })
  async updateStreak(
    @Param('userId') userId: string,
    @Body() dto: UpdateStreakDto,
  ) {
    await this.statisticsService.updateStreak(userId, dto.streak);
    return { success: true, message: 'Streak updated successfully' };
  }

  @Post(':userId/reset')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Reset user statistics (admin only)' })
  async resetStatistics(@Param('userId') userId: string) {
    await this.statisticsService.resetStatistics(userId);
    return { success: true, message: 'Statistics reset successfully' };
  }
}
