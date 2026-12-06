import {
  Injectable,
  UnauthorizedException,
  ConflictException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { UsersService } from '../users/users.service';
import { LoginDto, RegisterDto } from './dto/auth.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    // Check if email already exists
    const existing = await this.usersService.findByEmail(dto.email);
    if (existing) {
      throw new ConflictException('Email sudah terdaftar. Gunakan email lain.');
    }

    const user = await this.usersService.create(dto.name, dto.email, dto.password);
    const token = this.generateToken(user.id, user.email);

    return {
      access_token: token,
      user: this.usersService.sanitize(user),
    };
  }

  async login(dto: LoginDto) {
    const user = await this.usersService.findByEmail(dto.email);
    if (!user) {
      throw new UnauthorizedException('Email atau password salah.');
    }

    const isPasswordValid = await bcrypt.compare(dto.password, user.passwordHash);
    if (!isPasswordValid) {
      throw new UnauthorizedException('Email atau password salah.');
    }

    const token = this.generateToken(user.id, user.email);
    return {
      access_token: token,
      user: this.usersService.sanitize(user),
    };
  }

  async forgotPassword(email: string) {
    const user = await this.usersService.findByEmail(email);
    if (!user) {
      // Don't reveal if email exists
      return { message: 'Jika email terdaftar, link reset akan dikirim.' };
    }
    // In production: send email with reset link
    return { message: 'Link reset password telah dikirim ke email kamu.' };
  }

  private generateToken(userId: string, email: string): string {
    return this.jwtService.sign({ sub: userId, email });
  }

  async validateToken(payload: { sub: string; email: string }) {
    return this.usersService.findById(payload.sub);
  }
}
