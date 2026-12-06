import { Injectable, Inject } from '@nestjs/common';
import { v4 as uuidv4 } from 'uuid';
import * as bcrypt from 'bcryptjs';

export interface User {
  id: string;
  name: string;
  email: string;
  passwordHash: string;
  totalScore: number;
  currentLevel: number;
  streak: number;
  totalCorrect: number;
  totalQuestions: number;
  createdAt: string;
}

@Injectable()
export class UsersService {
  // In-memory fallback when Firebase is not configured
  private readonly inMemoryUsers: Map<string, User> = new Map();

  constructor(@Inject('FIRESTORE') private readonly firestore: FirebaseFirestore.Firestore | null) {}

  async findByEmail(email: string): Promise<User | null> {
    if (this.firestore) {
      const snapshot = await this.firestore
        .collection('users')
        .where('email', '==', email)
        .limit(1)
        .get();
      if (snapshot.empty) return null;
      const doc = snapshot.docs[0];
      return { id: doc.id, ...doc.data() } as User;
    }
    // In-memory fallback
    for (const user of this.inMemoryUsers.values()) {
      if (user.email === email) return user;
    }
    return null;
  }

  async findById(id: string): Promise<User | null> {
    if (this.firestore) {
      const doc = await this.firestore.collection('users').doc(id).get();
      if (!doc.exists) return null;
      return { id: doc.id, ...doc.data() } as User;
    }
    return this.inMemoryUsers.get(id) || null;
  }

  async create(name: string, email: string, password: string): Promise<User> {
    const passwordHash = await bcrypt.hash(password, 10);
    const user: User = {
      id: uuidv4(),
      name,
      email,
      passwordHash,
      totalScore: 0,
      currentLevel: 1,
      streak: 0,
      totalCorrect: 0,
      totalQuestions: 0,
      createdAt: new Date().toISOString(),
    };

    if (this.firestore) {
      await this.firestore.collection('users').doc(user.id).set(user);
    } else {
      this.inMemoryUsers.set(user.id, user);
    }
    return user;
  }

  async updateStats(userId: string, updates: Partial<User>): Promise<void> {
    if (this.firestore) {
      await this.firestore.collection('users').doc(userId).update(updates as Record<string, unknown>);
    } else {
      const user = this.inMemoryUsers.get(userId);
      if (user) {
        this.inMemoryUsers.set(userId, { ...user, ...updates });
      }
    }
  }

  sanitize(user: User): Omit<User, 'passwordHash'> {
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    const { passwordHash, ...sanitized } = user;
    return sanitized;
  }
}
