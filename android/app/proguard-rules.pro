# Flutter, CameraX, ML Kit et flutter_secure_storage embarquent leurs propres règles.
# N'ajouter ici que ce qu'un build release réel réclame.

# Aucun journal Android (Log.v/d/i) dans le binaire publié.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
