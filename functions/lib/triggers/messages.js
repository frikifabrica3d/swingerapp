"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onMessageCreated = void 0;
const functions = require("firebase-functions/v1");
const admin = require("firebase-admin");
const firebase_1 = require("../services/firebase");
const messaging_1 = require("../services/messaging");
/**
 * Trigger: Cuando se crea un mensaje nuevo en un match (chat thread).
 * Objetivo: Actualizar metadata del thread (lastMessage) y enviar Push.
 */
exports.onMessageCreated = functions.firestore
    .document('matches/{matchId}/messages/{messageId}')
    .onCreate(async (snapshot, context) => {
    const db = (0, firebase_1.getFirestore)();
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
        const participants = (matchData === null || matchData === void 0 ? void 0 : matchData.participants) || [];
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
            await (0, messaging_1.sendPushNotification)(receiverId, 'Nuevo mensaje 💬', snippet, {
                type: 'chat_message',
                matchId: matchId,
                senderId: senderId
            });
        }
    }
    catch (error) {
        console.error('Error in onMessageCreated:', error);
    }
    return null;
});
//# sourceMappingURL=messages.js.map