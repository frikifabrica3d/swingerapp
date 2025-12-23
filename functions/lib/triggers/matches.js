"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onSwipeCreated = void 0;
const functions = require("firebase-functions/v1");
const firebase_1 = require("../services/firebase");
const messaging_1 = require("../services/messaging");
/**
 * Trigger: Cuando se crea un Swipe (users/{userId}/swipes/{targetUid})
 * Objetivo: Detectar Match recíproco y crear documento en 'matches'.
 */
exports.onSwipeCreated = functions.firestore
    .document('users/{userId}/swipes/{targetUid}')
    .onCreate(async (snapshot, context) => {
    const db = (0, firebase_1.getFirestore)();
    const fromUid = context.params.userId;
    const toUid = context.params.targetUid;
    const swipeData = snapshot.data();
    const direction = swipeData.direction;
    // Solo nos interesan los likes/superlikes
    if (direction !== 'like' && direction !== 'superlike') {
        return null;
    }
    console.log(`Swipe detected: ${fromUid} -> ${toUid} (${direction})`);
    try {
        // Verificar si el OTRO usuario ya dio like
        const reciprocalDoc = await db
            .collection('users')
            .doc(toUid)
            .collection('swipes')
            .doc(fromUid)
            .get();
        if (!reciprocalDoc.exists) {
            // No hay reciprocidad aún
            return null;
        }
        const reciprocalData = reciprocalDoc.data();
        const reciprocalDirection = reciprocalData === null || reciprocalData === void 0 ? void 0 : reciprocalData.direction;
        if (reciprocalDirection === 'like' || reciprocalDirection === 'superlike') {
            // MATCH DETECTADO
            console.log(`Match FOUND between ${fromUid} and ${toUid}`);
            // ID determinista para evitar duplicados y condiciones de carrera
            const participants = [fromUid, toUid].sort();
            const matchId = participants.join('_');
            const matchRef = db.collection('matches').doc(matchId);
            // Transacción para asegurar creación atómica
            await db.runTransaction(async (transaction) => {
                const matchDoc = await transaction.get(matchRef);
                if (!matchDoc.exists) {
                    transaction.set(matchRef, {
                        participants: participants,
                        createdAt: admin.firestore.FieldValue.serverTimestamp(),
                        lastMessage: null,
                        lastMessageAt: admin.firestore.FieldValue.serverTimestamp(),
                        readBy: [],
                        matchDetails: {
                            [fromUid]: {
                                direction: direction,
                                timestamp: swipeData.createdAt || admin.firestore.FieldValue.serverTimestamp(),
                            },
                            [toUid]: {
                                direction: reciprocalDirection,
                                timestamp: (reciprocalData === null || reciprocalData === void 0 ? void 0 : reciprocalData.createdAt) || admin.firestore.FieldValue.serverTimestamp(),
                            }
                        },
                        userVisibilities: {
                            [fromUid]: true,
                            [toUid]: true
                        }
                    });
                }
            });
            // Notificar al usuario "inicial" (toUid) que acaba de conseguir un match
            // (El usuario actual fromUid ya lo sabe porque está en la app)
            // Opcional: Notificar a ambos para asegurar.
            await (0, messaging_1.sendPushNotification)(toUid, '¡Nuevo Match! 😍', 'Alguien también le gustas. ¡Saluda ahora!', { type: 'new_match', matchId: matchId });
            // Opcional: crear mensaje de sistema inicial
        }
    }
    catch (error) {
        console.error('Error in onSwipeCreated:', error);
    }
    return null;
});
const admin = require("firebase-admin"); // Necesario para FieldValue en el scope
//# sourceMappingURL=matches.js.map