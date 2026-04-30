#!/bin/bash

# Usage: ./create_app.sh NomProjet AliasBase AliasSource
PROJECT_NAME=$1
ALIAS_BASE=$2
ALIAS_SOURCE=$3

if [ -z "$PROJECT_NAME" ] || [ -z "$ALIAS_BASE" ] || [ -z "$ALIAS_SOURCE" ]; then
    echo "Usage: ./create_app.sh <NomProjet> <AliasBase> <AliasSource>"
    exit 1
fi

# 1. Création de l'arborescence complète
mkdir -p "$PROJECT_NAME/app/src/main/java/com/example/$PROJECT_NAME"
mkdir -p "$PROJECT_NAME/app/src/main/res/layout"
mkdir -p "$PROJECT_NAME/app/src/main/res/values"
mkdir -p "$PROJECT_NAME/app/src/main/res/raw"
mkdir -p "$PROJECT_NAME/gradle/wrapper"

# Chemins absolus pour les alias
cd "$PROJECT_NAME"
BASE_DIR=$(pwd)
SOURCE_DIR="$BASE_DIR/app/src/main/java/com/example/$PROJECT_NAME"

# 2. Copie des fichiers requis depuis le répertoire parent
FILES_TO_COPY=(.gitignore initgit.sh save.sh restore.sh gradlew)
for f in "${FILES_TO_COPY[@]}"; do
    [ -f "../$f" ] && cp "../$f" .
done
# Copie du dossier gradle wrapper s'il existe
[ -d "../gradle/wrapper" ] && cp -r ../gradle/wrapper ./gradle/

# S'assurer que gradlew est exécutable
[ -f "./gradlew" ] && chmod +x gradlew

# 3. Génération du Manifest (./app/src/main/AndroidManifest.xml)
cat <<EOM > ./app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.$PROJECT_NAME">
    <application android:label="$PROJECT_NAME" android:allowBackup="true">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOM

# 4. Génération du MainActivity.java (Bouton Close)
cat <<EOM > "$SOURCE_DIR/MainActivity.java"
package com.example.$PROJECT_NAME;

import android.app.Activity;
import android.os.Bundle;
import android.widget.Button;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Button btn = new Button(this);
        btn.setText("Hello World - Fermer l'appli");
        btn.setOnClickListener(v -> finish());
        setContentView(btn);
    }
}
EOM

# 5. Configuration Gradle
cat <<EOM > build.gradle
buildscript {
    repositories { google(); mavenCentral() }
    dependencies { classpath 'com.android.tools.build:gradle:8.2.0' }
}
allprojects {
    repositories { google(); mavenCentral() }
}
EOM

cat <<EOM > app/build.gradle
plugins { id 'com.android.application' }
android {
    namespace 'com.example.$PROJECT_NAME'
    compileSdk 34
    defaultConfig {
        applicationId "com.example.$PROJECT_NAME"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }
}
EOM

# 6. Génération du script build.sh
cat <<'EOM' > build.sh
#!/bin/bash
LOG_FILE="build_log.txt"
# On exécute le build et on capture TOUT (stdout et stderr)
./gradlew assembleDebug > "$LOG_FILE" 2>&1
STATUS=$?

# Copie immédiate des logs dans le presse-papier
cat "$LOG_FILE" | termux-clipboard-set

if [ $STATUS -eq 0 ]; then
    echo "Build réussi !"
    APK_OUT="app/build/outputs/apk/debug/app-debug.apk"
    DEST="/sdcard/Download/$(basename "$PWD").apk"
    cp "$APK_OUT" "$DEST" && echo "APK copié dans $DEST"
else
    echo "Erreur de build. Les messages d'erreur sont dans le presse-papier."
fi
EOM
chmod +x build.sh

# 7. Ajout des alias au .bashrc
echo "alias $ALIAS_BASE='cd $BASE_DIR'" >> ~/.bashrc
echo "alias $ALIAS_SOURCE='cd $SOURCE_DIR'" >> ~/.bashrc

# Actualisation de l'environnement
source ~/.bashrc

echo "Projet $PROJECT_NAME configuré. Alias '$ALIAS_BASE' et '$ALIAS_SOURCE' créés."
