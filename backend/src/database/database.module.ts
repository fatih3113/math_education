import { Module, Global } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as admin from 'firebase-admin';

const firebaseProvider = {
  provide: 'FIREBASE_APP',
  inject: [ConfigService],
  useFactory: (configService: ConfigService) => {
    if (admin.apps.length > 0) {
      return admin.apps[0];
    }

    const projectId = configService.get<string>('FIREBASE_PROJECT_ID');
    const privateKey = configService.get<string>('FIREBASE_PRIVATE_KEY');
    const clientEmail = configService.get<string>('FIREBASE_CLIENT_EMAIL');

    // If Firebase credentials are not configured, use a mock/emulator setup
    if (!projectId || !privateKey || !clientEmail) {
      console.warn('⚠️  Firebase credentials not configured. Running in offline/mock mode.');
      console.warn('   Set FIREBASE_PROJECT_ID, FIREBASE_PRIVATE_KEY, FIREBASE_CLIENT_EMAIL in .env');
      return null;
    }

    return admin.initializeApp({
      credential: admin.credential.cert({
        projectId,
        privateKey: privateKey.replace(/\\n/g, '\n'),
        clientEmail,
      }),
      databaseURL: configService.get<string>('FIREBASE_DATABASE_URL'),
    });
  },
};

const firestoreProvider = {
  provide: 'FIRESTORE',
  inject: ['FIREBASE_APP'],
  useFactory: (firebaseApp: admin.app.App | null) => {
    if (!firebaseApp) {
      console.warn('⚠️  Firestore not available - Firebase not configured.');
      return null;
    }
    return firebaseApp.firestore();
  },
};

@Global()
@Module({
  providers: [firebaseProvider, firestoreProvider],
  exports: ['FIREBASE_APP', 'FIRESTORE'],
})
export class DatabaseModule {}
