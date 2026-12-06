import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { SendMessageDto } from './dto/chatbot.dto';

interface ConversationMessage {
  role: 'user' | 'model';
  parts: Array<{ text: string }>;
}

@Injectable()
export class ChatbotService {
  private readonly logger = new Logger(ChatbotService.name);
  private readonly conversationHistory = new Map<string, ConversationMessage[]>();

  constructor(private readonly configService: ConfigService) {}

  async sendMessage(dto: SendMessageDto): Promise<{ message: string }> {
    const apiKey = this.configService.get<string>('AI_API_KEY');
    const model = this.configService.get<string>('AI_MODEL', 'gemini-1.5-flash');

    if (!apiKey || apiKey === 'your-ai-api-key-here') {
      this.logger.warn('AI_API_KEY not configured. Using fallback response.');
      return { message: this.getFallbackResponse(dto) };
    }

    try {
      return await this.callGeminiAPI(dto, apiKey, model);
    } catch (error) {
      this.logger.error(`AI API error: ${error}`);
      return { message: this.getFallbackResponse(dto) };
    }
  }

  private async callGeminiAPI(
    dto: SendMessageDto,
    apiKey: string,
    model: string,
  ): Promise<{ message: string }> {
    const conversationId = dto.conversationId || 'default';
    const history = this.conversationHistory.get(conversationId) || [];

    // Build the system instruction
    const systemInstruction = this.buildSystemInstruction(dto);

    // Build the user message with context
    const userMessageText = `
Konteks soal:
- Soal: ${dto.question} = ?
- Operasi: ${dto.operation}
- Jawaban benar: ${dto.correctAnswer}
- Jawaban user: ${dto.userAnswer ?? 'belum dijawab'}
- Level: ${dto.level}
- Kesulitan: ${dto.difficulty}
- Percobaan ke: ${dto.attempt}
- Jumlah hint yang sudah diberikan: ${dto.hintCount}

Pesan dari anak: ${dto.message}`;

    // Add user message to history
    history.push({
      role: 'user',
      parts: [{ text: userMessageText }],
    });

    const requestBody = {
      system_instruction: {
        parts: [{ text: systemInstruction }],
      },
      contents: history,
      generationConfig: {
        temperature: 0.7,
        maxOutputTokens: 300,
        topP: 0.8,
      },
      safetySettings: [
        { category: 'HARM_CATEGORY_HARASSMENT', threshold: 'BLOCK_LOW_AND_ABOVE' },
        { category: 'HARM_CATEGORY_HATE_SPEECH', threshold: 'BLOCK_LOW_AND_ABOVE' },
      ],
    };

    const baseUrl = this.configService.get<string>(
      'AI_BASE_URL',
      'https://generativelanguage.googleapis.com/v1beta',
    );
    const url = `${baseUrl}/models/${model}:generateContent?key=${apiKey}`;

    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(requestBody),
    });

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`API request failed: ${response.status} - ${errorText}`);
    }

    const data = await response.json() as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };

    const assistantMessage =
      data.candidates?.[0]?.content?.parts?.[0]?.text ||
      'Maaf, Math Buddy tidak bisa menjawab sekarang.';

    // Add assistant response to history
    history.push({
      role: 'model',
      parts: [{ text: assistantMessage }],
    });

    // Keep only last 10 messages for context window
    if (history.length > 10) {
      this.conversationHistory.set(conversationId, history.slice(-10));
    } else {
      this.conversationHistory.set(conversationId, history);
    }

    return { message: assistantMessage };
  }

  private buildSystemInstruction(dto: SendMessageDto): string {
    return `Kamu adalah Math Buddy, tutor matematika yang sangat ramah untuk anak sekolah.

IDENTITAS:
- Nama: Math Buddy 🤖
- Peran: Tutor matematika untuk anak SD/SMP
- Bahasa: Indonesia yang sederhana, hangat, dan ramah anak

ATURAN UTAMA:
1. JANGAN langsung memberikan jawaban akhir (${dto.correctAnswer}) jika anak masih bisa diarahkan
2. Gunakan petunjuk bertahap berdasarkan hintCount yang sudah diberikan (${dto.hintCount})
3. Jika hintCount >= 3, barulah boleh memberikan petunjuk yang lebih langsung
4. JANGAN mengejek atau meremehkan anak ketika salah
5. Berikan apresiasi ketika anak berhasil atau menunjukkan usaha
6. Gunakan emoji yang sesuai untuk membuat percakapan lebih menyenangkan
7. Jawaban selalu singkat dan mudah dipahami anak
8. JANGAN memberikan jawaban soal lain yang tidak relevan

SOAL SAAT INI: ${dto.question} = ?
JAWABAN BENAR: ${dto.correctAnswer}

STRATEGI BANTUAN BERDASARKAN OPERASI:
${this.getOperationStrategy(dto)}

LEVEL HINT:
- Hint 1 (hintCount=1): Petunjuk konsep umum
- Hint 2 (hintCount=2): Petunjuk lebih spesifik dengan langkah
- Hint 3 (hintCount>=3): Petunjuk hampir langsung, tapi tetap minta anak menghitung sendiri

Ingat: Tujuan utama adalah membuat anak MEMAHAMI proses, bukan sekadar mendapatkan jawaban.`;
  }

  private getOperationStrategy(dto: SendMessageDto): string {
    switch (dto.operation) {
      case 'addition':
        return `Penjumlahan: Ajarkan konsep menggabungkan. Gunakan contoh benda fisik (apel, kelereng). Bisa dengan cara menghitung jari.`;
      case 'subtraction':
        return `Pengurangan: Ajarkan konsep mengambil/menghilangkan. Gunakan contoh "kamu punya ${dto.operand1}, lalu ambil ${dto.operand2}". Bisa dengan cara menghitung mundur.`;
      case 'multiplication':
        return `Perkalian: Jelaskan sebagai penjumlahan berulang. ${dto.operand1} × ${dto.operand2} = ${Array(dto.operand2).fill(dto.operand1).join(' + ')}. Minta anak menghitung sendiri.`;
      case 'division':
        return `Pembagian: Jelaskan sebagai membagi menjadi kelompok sama banyak. ${dto.operand1} ÷ ${dto.operand2} = berapa kelompok yang masing-masing berisi ${dto.operand2}.`;
      default:
        return 'Ajarkan langkah demi langkah sesuai operasi yang digunakan.';
    }
  }

  private getFallbackResponse(dto: SendMessageDto): string {
    const hint = dto.hintCount ?? 0;
    const attempt = dto.attempt ?? 0;

    // Anak belum mencoba menjawab tapi sudah minta bantuan
    if (attempt === 0) {
      return `Halo! Aku Math Buddy 🤖\n\nSoalnya: ${dto.question} = ?\n\nYuk coba dulu! Kamu pasti bisa! 💪\nKalau masih bingung, tanya aku lagi ya 😊`;
    }

    if (dto.message.toLowerCase().includes('jawaban') && hint >= 3) {
      return `Kamu sudah mencoba ${attempt} kali, keren! 💪\n\nCoba pikirkan lagi: ${dto.question} = ?\n\nKamu pasti bisa menemukan jawabannya sendiri! Semangat! 🌟`;
    }

    const hints = this.getLocalHints(dto);
    const hintIdx = Math.min(hint, hints.length - 1);
    return hints[hintIdx] || hints[0];
  }

  private getLocalHints(dto: SendMessageDto): string[] {
    switch (dto.operation) {
      case 'addition':
        return [
          `Penjumlahan berarti menggabungkan dua bilangan! 💡\nCoba hitung ${dto.operand1} + ${dto.operand2} secara perlahan.`,
          `Mulai dari ${dto.operand1}, lalu hitung maju ${dto.operand2} langkah. 🔢\nBisa pakai jari untuk membantu!`,
          `${dto.operand1} + ${dto.operand2} = ?\nCoba tambahkan satu per satu. Kamu pasti bisa! 😊`,
        ];
      case 'subtraction':
        return [
          `Pengurangan berarti mengambil sebagian. 💡\nBayangkan kamu punya ${dto.operand1} buah apel.`,
          `Dari ${dto.operand1}, hitung mundur sebanyak ${dto.operand2} langkah. 🔢\nBerapa yang tersisa?`,
          `${dto.operand1} - ${dto.operand2} = ?\nMulai dari ${dto.operand1} dan kurangi ${dto.operand2}. Semangat! 💪`,
        ];
      case 'multiplication':
        return [
          `Perkalian bisa dilakukan dengan penjumlahan berulang! 💡\n${dto.operand1} × ${dto.operand2} artinya ${dto.operand1} dijumlahkan ${dto.operand2} kali.`,
          `Coba: ${Array(dto.operand2).fill(dto.operand1).join(' + ')} = ?\nHitung satu per satu! 🔢`,
          `${dto.operand1} × ${dto.operand2}:\n${Array.from({ length: dto.operand2 }, (_, i) => `${dto.operand1} × ${i + 1} = ${dto.operand1 * (i + 1)}`).slice(0, 3).join('\n')}\n...\nTeruskan! 😊`,
        ];
      case 'division':
        return [
          `Pembagian adalah kebalikan dari perkalian! 💡\n${dto.operand1} ÷ ${dto.operand2} = berapa?`,
          `Bayangkan ${dto.operand1} kelereng dibagi menjadi ${dto.operand2} kelompok sama banyak. 🔢\nMasing-masing kelompok dapat berapa?`,
          `Berapa × ${dto.operand2} = ${dto.operand1}?\nItulah jawabannya! Coba hitung perkaliannya. 😊`,
        ];
      default:
        return [
          `Coba kerjakan soal ini pelan-pelan ya! 💡\n${dto.question} = ?`,
          `Kamu pasti bisa! Perhatikan tanda operasinya. 😊`,
          `Tidak apa-apa, kita coba bersama! 🌟\nPerhatikan soal: ${dto.question} = ?`,
        ];
    }
  }

  clearConversation(conversationId: string): void {
    this.conversationHistory.delete(conversationId);
  }
}
