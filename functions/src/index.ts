import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

admin.initializeApp();
const db = admin.firestore();

/// Ліміт Firebase на одну партію записів.
const BATCH_SIZE = 500;

interface SupabaseFileObject {
  name: string;
  [key: string]: unknown;
}

/**
 * Хмарна функція Firebase: запускається автоматично при видаленні облікового
 * запису з Firebase Auth (консоль, Admin SDK, скидання через консоль тощо).
 * Видаляє всі пов'язані дані користувача з Firestore та Supabase Storage.
 *
 * Що видаляє:
 *  • профіль — `users/{uid}`
 *  • виїзди — `trips` де `userId == uid` + улова `trips/{tripId}/catches/{catchId}`
 *  • водойми — `water_bodies` де `userId == uid`
 *  • снасті — `tackle` де `userId == uid`
 *  • аватери — файли у bucket `photos` з префіксом `photos/{uid}/`
 *
 * Розгортання:
 *   1. npm install -g firebase-tools   (або npx firebase)
 *   2. firebase login
 *   3. cd functions && npm install
 *   4. firebase init functions   (обрати існуючий проєкт fishlog-cbb8f, TypeScript)
 *   5. firebase deploy --only functions
 *
 * Примітки:
 *  • Тригер auth.user().onDelete працює навіть на плані Spark.
 *  • Виклик Supabase Storage з функції — вихідний мережевий запит, тому для
 *    видалення аватарів потрібен план Blaze та змінні середовища:
 *      firebase functions:config:set supabase.url="https://<project>.supabase.co"
 *      firebase functions:config:set supabase.service_role_key="<secret key>"
 *    Ключ service_role береться з Supabase Dashboard → Settings → API.
 *    Якщо не налаштовано — функція видалить дані Firestore і пропустить аватери.
 */
export const onUserDeleted = functions.auth.user().onDelete(async (user) => {
  const uid = user.uid;
  console.log(`Початок очищення даних видаленого користувача ${uid}`);

  const toDelete: FirebaseFirestore.DocumentReference[] = [];

  // 1. Профіль користувача.
  toDelete.push(db.collection('users').doc(uid));

  // 2. Виїзди користувача + підколекція улову trips/{tripId}/catches.
  const tripsSnap = await db.collection('trips').where('userId', '==', uid).get();
  for (const doc of tripsSnap.docs) {
    const catches = await doc.ref.collection('catches').listDocuments();
    toDelete.push(...catches);
    toDelete.push(doc.ref);
  }

  // 3. Водойми користувача.
  const bodiesSnap = await db
    .collection('water_bodies')
    .where('userId', '==', uid)
    .get();
  for (const doc of bodiesSnap.docs) toDelete.push(doc.ref);

  // 4. Снасті користувача.
  const tackleSnap = await db.collection('tackle').where('userId', '==', uid).get();
  for (const doc of tackleSnap.docs) toDelete.push(doc.ref);

  // 5. Видаляємо партіями по 500 (ліміт Firestore).
  for (let i = 0; i < toDelete.length; i += BATCH_SIZE) {
    const batch = db.batch();
    for (const ref of toDelete.slice(i, i + BATCH_SIZE)) batch.delete(ref);
    await batch.commit();
  }

  // 6. Аватери у Supabase Storage (якщо налаштовано).
  await deleteSupabaseAvatars(uid);

  console.log(`Очищення завершено: видалено ${toDelete.length} документів користувача ${uid}`);
});

/**
 * Видаляє файли аватарів користувача з Supabase Storage bucket `photos`.
 * Потім не падає, якщо змінні середовища не налаштовані.
 */
async function deleteSupabaseAvatars(uid: string): Promise<void> {
  const config = functions.config().supabase as
    | { url?: string; service_role_key?: string }
    | undefined;
  const baseUrl = config?.url;
  const serviceKey = config?.service_role_key;
  if (!baseUrl || !serviceKey) {
    console.log(
      'Supabase не налаштовано у функціях — пропускаємо видалення аватарів.',
    );
    return;
  }

  const base = baseUrl.endsWith('/') ? baseUrl.slice(0, -1) : baseUrl;

  // Список файлів під префіксом photos/<uid>/
  const listRes = await fetch(`${base}/storage/v1/object/list/photos`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${serviceKey}`,
      apikey: serviceKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ prefix: `${uid}/` }),
  });

  if (!listRes.ok) {
    console.warn(
      `Не вдалося отримати список файлів Supabase для ${uid}:`,
      await listRes.text(),
    );
    return;
  }

  const files = (await listRes.json()) as SupabaseFileObject[];
  const paths = files.map((f) => f.name).filter((p): p is string => Boolean(p));
  if (paths.length === 0) return;

  // Видалення файлів порціями.
  for (let i = 0; i < paths.length; i += BATCH_SIZE) {
    const chunk = paths.slice(i, i + BATCH_SIZE);
    const delRes = await fetch(`${base}/storage/v1/object/delete/`, {
      method: 'DELETE',
      headers: {
        Authorization: `Bearer ${serviceKey}`,
        apikey: serviceKey,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(chunk),
    });
    if (!delRes.ok) {
      console.warn(
        `Не вдалося видалити порцію файлів Supabase для ${uid}:`,
        await delRes.text(),
      );
    }
  }
}
