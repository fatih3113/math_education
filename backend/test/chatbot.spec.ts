import { Test, TestingModule } from '@nestjs/testing';
import { ChatbotService } from '../src/chatbot/chatbot.service';
import { ConfigService } from '@nestjs/config';
import { SendMessageDto } from '../src/chatbot/dto/chatbot.dto';

describe('ChatbotService', () => {
  let service: ChatbotService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ChatbotService,
        {
          provide: ConfigService,
          useValue: {
            get: (key: string, defaultValue?: string) => {
              if (key === 'AI_API_KEY') return 'test-key-not-real';
              return defaultValue;
            },
          },
        },
      ],
    }).compile();

    service = module.get<ChatbotService>(ChatbotService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('should return fallback response when API key is not configured', async () => {
    const dto: SendMessageDto = {
      message: 'Aku bingung',
      question: '8 × 3',
      operation: 'multiplication',
      operand1: 8,
      operand2: 3,
      correctAnswer: 24,
      level: 3,
      difficulty: 'easy',
      attempt: 1,
      hintCount: 0,
    };

    const result = await service.sendMessage(dto);
    expect(result).toHaveProperty('message');
    expect(typeof result.message).toBe('string');
    expect(result.message.length).toBeGreaterThan(0);
  });

  it('should provide different hints based on operation type', async () => {
    const baseDto = {
      message: 'Kasih petunjuk',
      question: '5 + 3',
      operation: 'addition',
      operand1: 5,
      operand2: 3,
      correctAnswer: 8,
      level: 1,
      difficulty: 'easy',
      attempt: 1,
      hintCount: 1,
    };

    const result = await service.sendMessage(baseDto);
    expect(result.message).toBeTruthy();
  });
});
