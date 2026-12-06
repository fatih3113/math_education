import {
  Controller,
  Get,
  Put,
  Param,
  Body,
  HttpCode,
  HttpStatus,
  NotFoundException,
} from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';
import { UsersService } from './users.service';
import { IsNumber, IsOptional, Min } from 'class-validator';

class UpdateUserStatsDto {
  @IsNumber() @IsOptional() totalScore?: number;
  @IsNumber() @IsOptional() @Min(1) currentLevel?: number;
  @IsNumber() @IsOptional() streak?: number;
  @IsNumber() @IsOptional() totalCorrect?: number;
  @IsNumber() @IsOptional() totalQuestions?: number;
}

@ApiTags('users')
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get(':userId')
  @ApiOperation({ summary: 'Get user profile by ID' })
  async getUser(@Param('userId') userId: string) {
    const user = await this.usersService.findById(userId);
    if (!user) throw new NotFoundException('User tidak ditemukan.');
    return this.usersService.sanitize(user);
  }

  @Put(':userId/stats')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Update user game stats (score, level, streak, etc.)' })
  async updateStats(
    @Param('userId') userId: string,
    @Body() dto: UpdateUserStatsDto,
  ) {
    const user = await this.usersService.findById(userId);
    if (!user) throw new NotFoundException('User tidak ditemukan.');

    await this.usersService.updateStats(userId, dto);
    const updated = await this.usersService.findById(userId);
    return this.usersService.sanitize(updated!);
  }
}
