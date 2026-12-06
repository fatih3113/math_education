import {
  IsString,
  IsNumber,
  IsOptional,
  IsNotEmpty,
  Min,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class SendMessageDto {
  @ApiProperty({ example: 'Aku bingung dengan soal ini' })
  @IsString()
  @IsNotEmpty()
  message: string;

  @ApiProperty({ example: '8 × 3' })
  @IsString()
  @IsNotEmpty()
  question: string;

  @ApiProperty({ example: 'multiplication' })
  @IsString()
  operation: string;

  @ApiProperty({ example: 8 })
  @IsNumber()
  operand1: number;

  @ApiProperty({ example: 3 })
  @IsNumber()
  operand2: number;

  @ApiProperty({ example: 24 })
  @IsNumber()
  correctAnswer: number;

  @ApiProperty({ example: 16, required: false })
  @IsNumber()
  @IsOptional()
  userAnswer?: number;

  @ApiProperty({ example: 3 })
  @IsNumber()
  level: number;

  @ApiProperty({ example: 'easy' })
  @IsString()
  difficulty: string;

  @ApiProperty({ example: 2 })
  @IsNumber()
  @Min(0)
  attempt: number;

  @ApiProperty({ example: 1 })
  @IsNumber()
  hintCount: number;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  conversationId?: string;

  @ApiProperty({ required: false })
  @IsString()
  @IsOptional()
  userId?: string;
}
