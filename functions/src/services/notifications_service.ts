
import { getFirestore } from './firebase';
import * as admin from 'firebase-admin';

export interface AppNotification {
    type: 'match' | 'message' | 'like' | 'comment';
    title: string;
    body: string;
    targetId: string; // matchId or postId
    senderId: string;
    senderName?: string;
    createdAt: admin.firestore.FieldValue;
    read: boolean;
}

export const createNotification = async (
    userId: string,
    notification: Omit<AppNotification, 'createdAt' | 'read'>
) => {
    const db = getFirestore();
    await db.collection('users').doc(userId).collection('notifications').add({
        ...notification,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        read: false,
    });
};
