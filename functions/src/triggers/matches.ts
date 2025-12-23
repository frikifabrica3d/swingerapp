import * as functions from 'firebase-functions/v1';
import * as admin from 'firebase-admin';
import { getFirestore } from '../services/firebase';
import { sendPushNotification } from '../services/messaging';
import { createNotification } from '../services/notifications_service';

/**
 * Trigger: Cuando se crea un Swipe (users/{userId}/swipes/{targetUid})
 * Objetivo: Detectar Match recíproco y crear documento en 'matches'.
 */
export const onSwipeCreated = functions.firestore
    .document('users/{userId}/swipes/{targetUid}')
    .onCreate(async (snapshot: functions.firestore.QueryDocumentSnapshot, context: functions.EventContext) => {
        const db = getFirestore();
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
            const reciprocalDirection = reciprocalData?.direction;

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
                                    timestamp: reciprocalData?.createdAt || admin.firestore.FieldValue.serverTimestamp(),
                                }
                            },
                            userVisibilities: { // Para soft delete, si se implementa
                                [fromUid]: true,
                                [toUid]: true
                            }
                        });
                    }
                });

                // Notificar al usuario "inicial" (toUid) que acaba de conseguir un match
                // (El usuario actual fromUid ya lo sabe porque está en la app)
                // Opcional: Notificar a ambos para asegurar.

                await sendPushNotification(
                    toUid,
                    '¡Nuevo Match! 😍',
                    'Alguien también le gustas. ¡Saluda ahora!',
                    { type: 'new_match', matchId: matchId }
                );

                // Persist notification for toUid
                await createNotification(toUid, {
                    type: 'match',
                    title: '¡Nuevo Match! 😍',
                    body: 'Alguien también le gustas. ¡Saluda ahora!',
                    targetId: matchId,
                    senderId: fromUid,
                });

                // Persist notification for fromUid (so they have history)
                await createNotification(fromUid, {
                    type: 'match',
                    title: '¡Nuevo Match! 😍',
                    body: 'Has hecho match con alguien nuevo.',
                    targetId: matchId,
                    senderId: toUid,
                });

                // Opcional: crear mensaje de sistema inicial
            }

        } catch (error) {
            console.error('Error in onSwipeCreated:', error);
        }
        return null;
    });


