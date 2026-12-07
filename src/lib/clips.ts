// Vidéo du commerce : 10 secondes filmées (ou choisies dans la galerie), envoyées dans le stockage public « clips ».
// Le client la voit sans le son et en boucle (ClipPlayer), en haut de la fiche du commerce.
import * as FileSystem from 'expo-file-system/legacy';
import * as ImagePicker from 'expo-image-picker';
import { t } from './i18n';
import { supabase } from './supabase';

const BUCKET = 'clips';
export const CLIP_SECONDS = 10;
const MAX_BYTES = 45 * 1024 * 1024;

// Décodage base64 rapide (table de correspondance) : une vidéo fait plusieurs Mo
const LOOKUP = (() => {
  const a = new Uint8Array(128);
  const s = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  for (let i = 0; i < s.length; i++) a[s.charCodeAt(i)] = i;
  return a;
})();

function base64ToBytes(b64: string): Uint8Array {
  const clean = b64.replace(/[^A-Za-z0-9+/]/g, '');
  const len = clean.length;
  const out = new Uint8Array(Math.floor((len * 3) / 4));
  let o = 0;
  let i = 0;
  for (; i + 3 < len; i += 4) {
    const n = (LOOKUP[clean.charCodeAt(i)] << 18) | (LOOKUP[clean.charCodeAt(i + 1)] << 12) | (LOOKUP[clean.charCodeAt(i + 2)] << 6) | LOOKUP[clean.charCodeAt(i + 3)];
    out[o++] = (n >> 16) & 255;
    out[o++] = (n >> 8) & 255;
    out[o++] = n & 255;
  }
  const rest = len - i;
  if (rest >= 2) {
    const n = (LOOKUP[clean.charCodeAt(i)] << 18) | (LOOKUP[clean.charCodeAt(i + 1)] << 12) | (rest === 3 ? LOOKUP[clean.charCodeAt(i + 2)] << 6 : 0);
    out[o++] = (n >> 16) & 255;
    if (rest === 3) out[o++] = (n >> 8) & 255;
  }
  return out.subarray(0, o);
}

export function clipUrl(path: string | null | undefined): string | null {
  if (!path) return null;
  return supabase.storage.from(BUCKET).getPublicUrl(path).data.publicUrl;
}

// Filme ou choisit la vidéo, l'envoie et renvoie son chemin (null si la personne a annulé)
export async function recordShopClip(shopId: string, source: 'camera' | 'library'): Promise<string | null> {
  const perm = source === 'camera' ? await ImagePicker.requestCameraPermissionsAsync() : await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) {
    throw new Error(source === 'camera' ? t("Autorisez l'appareil photo dans les réglages du téléphone.") : t("Autorisez l'accès aux photos dans les réglages du téléphone."));
  }
  const opts: ImagePicker.ImagePickerOptions = {
    mediaTypes: ['videos'],
    videoMaxDuration: CLIP_SECONDS,
    videoQuality: ImagePicker.UIImagePickerControllerQualityType.Medium,
    allowsEditing: true,
  };
  const res = source === 'camera' ? await ImagePicker.launchCameraAsync(opts) : await ImagePicker.launchImageLibraryAsync(opts);
  if (res.canceled || !res.assets?.[0]) return null;
  const asset = res.assets[0];
  // duration est en millisecondes (petite marge pour l'arrondi)
  if (asset.duration != null && asset.duration > (CLIP_SECONDS + 0.5) * 1000) {
    throw new Error(t('La vidéo doit durer {n} secondes au plus. Raccourcissez-la ou filmez-en une nouvelle.', { n: CLIP_SECONDS }));
  }
  const info = await FileSystem.getInfoAsync(asset.uri);
  if (info.exists && info.size != null && info.size > MAX_BYTES) {
    throw new Error(t('Vidéo trop lourde. Filmez-la directement depuis l’appli, en qualité normale.'));
  }
  const b64 = await FileSystem.readAsStringAsync(asset.uri, { encoding: FileSystem.EncodingType.Base64 });
  const ext = /\.mov$/i.test(asset.uri) || asset.mimeType === 'video/quicktime' ? 'mov' : 'mp4';
  const name = `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
  const path = `shops/${shopId}/${name}.${ext}`;
  // Envoyée en video/mp4 : les vidéos d'iPhone (.mov, H.264) se lisent alors aussi sur Android
  const { error } = await supabase.storage.from(BUCKET).upload(path, base64ToBytes(b64), { contentType: 'video/mp4', upsert: false });
  if (error) throw error;
  return path;
}

export async function deleteClip(path: string | null | undefined): Promise<void> {
  if (!path) return;
  try {
    await supabase.storage.from(BUCKET).remove([path]);
  } catch {
    // la vidéo reste dans le stockage : sans gravité
  }
}
