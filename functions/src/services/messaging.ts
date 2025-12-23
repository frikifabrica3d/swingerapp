
import { getFirestore, getMessaging } from './firebase';


/**
 * Envía una notificación push a un usuario específico.
 * Busca todos los tokens activos en users/{uid}/fcm_tokens
 */
export async function sendPushNotification(
    userId: string,
    title: string,
    body: string,
    data: { [key: string]: string } = {}
) {
    const db = getFirestore();
    const messaging = getMessaging();

    try {
        // 1. Obtener tokens del usuario
        const tokensSnap = await db
            .collection('users')
            .doc(userId)
            .collection('fcm_tokens')
            .get();

        if (tokensSnap.empty) {
            console.log(`No FCM tokens found for user ${userId}`);
            return;
        }

        const tokens = tokensSnap.docs.map((doc) => doc.data().token as string);
        const validTokens = tokens.filter((t) => t && t.length > 0);

        if (validTokens.length === 0) return;

        // 2. Preparar mensaje multicast
        const message = {
            notification: {
                title,
                body,
            },
            data: {
                ...data,
                click_action: 'FLUTTER_NOTIFICATION_CLICK', // Estandar para flutter
            },
            tokens: validTokens,
        };

        // 3. Enviar
        const response = await messaging.sendEachForMulticast(message);

        // 4. Limpiar tokens inválidos (opcional pero recomendado)
        if (response.failureCount > 0) {
            const failedTokens: string[] = [];
            response.responses.forEach((resp, idx) => {
                if (!resp.success) {
                    failedTokens.push(validTokens[idx]);
                }
            });
            console.log(`Failed to send to ${failedTokens.length} tokens for user ${userId}`);

            // Aquí se podría implementar lógica para borrar tokens inválidos de Firestore
            // Promise.all(failedTokens.map(t => db.collection(...).doc(t).delete()));
        }

        console.log(`Push sent to ${userId}: ${response.successCount} success`);
    } catch (error) {
        console.error(`Error sending push to ${userId}:`, error);
    }
}
