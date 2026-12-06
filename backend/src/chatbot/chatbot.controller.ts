import { Controller, Post, Body, Get, Param, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ChatbotService } from './chatbot.service';
import { SendMessageDto } from './dto/chatbot.dto';

@ApiTags('chatbot')
@Controller('chatbot')
export class ChatbotController {
  constructor(private readonly chatbotService: ChatbotService) {}

  @Post('message')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Send message to Math Buddy chatbot' })
  async sendMessage(@Body() dto: SendMessageDto) {
    return this.chatbotService.sendMessage(dto);
  }

  @Get('conversations/:conversationId')
  @ApiOperation({ summary: 'Get conversation history' })
  async getConversation(@Param('conversationId') conversationId: string) {
    // History is stored in memory per session
    return { messages: [], conversationId };
  }

  @Post('conversations/:conversationId/clear')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Clear conversation history' })
  async clearConversation(@Param('conversationId') conversationId: string) {
    this.chatbotService.clearConversation(conversationId);
    return { message: 'Conversation cleared' };
  }
}
