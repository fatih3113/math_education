import {
  Controller,
  Post,
  Put,
  Get,
  Body,
  Param,
  Query,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';
import { GameService } from './game.service';
import {
  IsString, IsNumber, IsBoolean, IsOptional,
  IsNotEmpty, Min,
} from 'class-validator';

class CreateSessionDto {
  @IsString() userId: string;
  @IsNumber() level: number;
  @IsString() operation: string;
  @IsString() difficulty: string;
}

class FinishSessionDto {
  @IsNumber() score: number;
  @IsNumber() correct: number;
  @IsNumber() wrong: number;
  @IsNumber() hintsUsed: number;
  @IsNumber() bestCombo: number;
  @IsNumber() totalTimeSeconds: number;
}

class RecordAnswerDto {
  @IsString() userId: string;
  @IsString() sessionId: string;
  @IsString() questionId: string;
  @IsString() operation: string;
  @IsNumber() operand1: number;
  @IsNumber() operand2: number;
  @IsNumber() correctAnswer: number;
  @IsNumber() userAnswer: number;
  @IsBoolean() isCorrect: boolean;
  @IsNumber() @Min(1) attempt: number;
  @IsBoolean() usedHint: boolean;
  @IsNumber() responseTimeMs: number;
}

@ApiTags('game')
@Controller('game')
export class GameController {
  constructor(private readonly gameService: GameService) {}

  @Post('sessions')
  @ApiOperation({ summary: 'Start a new game session' })
  async createSession(@Body() dto: CreateSessionDto) {
    return this.gameService.createSession(dto);
  }

  @Put('sessions/:sessionId/finish')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Finish a game session' })
  async finishSession(
    @Param('sessionId') sessionId: string,
    @Body() dto: FinishSessionDto,
  ) {
    return this.gameService.finishSession(sessionId, dto);
  }

  @Post('answers')
  @ApiOperation({ summary: 'Record an answer' })
  async recordAnswer(@Body() dto: RecordAnswerDto) {
    return this.gameService.recordAnswer(dto);
  }

  @Get('sessions')
  @ApiOperation({ summary: 'Get user game sessions' })
  async getUserSessions(
    @Query('userId') userId: string,
    @Query('limit') limit?: string,
  ) {
    return this.gameService.getUserSessions(userId, limit ? parseInt(limit) : 10);
  }
}
