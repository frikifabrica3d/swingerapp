
import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { getFirestore } from '../services/firebase';
import { sendPushNotification } from '../services/messaging';
import { createNotification } from '../services/notifications_service';

/**
 * Trigger: Cuando se crea un mensaje nuevo en un match (chat thread).
 * Objetivo: Actualizar metadata del thread (lastMessage) y enviar Push.
 */
export const onMessageCreated = functions.firestore
    .document('matches/{matchId}/messages/{messageId}')
    .onCreate(async (snapshot: functions.firestore.QueryDocumentSnapshot, context: functions.EventContext) => {
        const db = getFirestore();
        const matchId = context.params.matchId;
        const messageData = snapshot.data();

        // Validar datos mínimos
        const text = messageData.text || '📷 Imagen';
        const senderId = messageData.senderId;

        if (!senderId) {
            console.error('Message missing senderId');
            return null;
        }

        try {
            // 1. Obtener el match para saber quiénes son los participantes
            const matchRef = db.collection('matches').doc(matchId);
            const matchDoc = await matchRef.get();

            if (!matchDoc.exists) {
                console.error(`Match ${matchId} does not exist for message.`);
                return null;
            }

            const matchData = matchDoc.data();
            const participants: string[] = matchData?.participants || [];

            // 2. Identificar el receptor (el que NO es el sender)
            const receiverId = participants.find(uid => uid !== senderId);

            // 3. Actualizar el documento padre (thread) para la lista de chats
            // Usamos el snippet para la vista previa
            const snippet = text.length > 50 ? text.substring(0, 50) + '...' : text;

            await matchRef.update({
                lastMessage: snippet,
                lastMessageSenderId: senderId,
                lastMessageAt: messageData.createdAt || admin.firestore.FieldValue.serverTimestamp(),
                // Reiniciamos readBy para que solo contenga al sender (el otro lo tiene unread)
                readBy: [senderId]
            });

            // 4. Enviar Push Notification al receptor
            if (receiverId) {
                // TODO: Comprobar si el receiver tiene el chat muteado (consultar settings)
                await sendPushNotification(
                    receiverId,
                    'Nuevo mensaje 💬',
                    snippet,
                    {
                        type: 'chat_message',
                        matchId: matchId,
                        senderId: senderId
                    }
                );

                // Persist notification for receiver
                await createNotification(receiverId, {
                    type: 'message',
                    title: 'Nuevo mensaje 💬',
                    body: snippet,
                    targetId: matchId,
                    senderId: senderId,
                });
            }

        } catch (error) {
            console.error('Error in onMessageCreated:', error);
        }
        return null;
    });
