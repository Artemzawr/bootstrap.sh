#!/usr/bin/env bash
set -e
mkdir -p app/src/main/java/com/swill/overlay
mkdir -p app/src/main/res/layout app/src/main/res/xml app/src/main/res/values app/src/main/res/drawable
mkdir -p .github/workflows

cat > settings.gradle <<'EOF'
include ':app'
EOF

cat > build.gradle <<'EOF'
buildscript {
    repositories { google(); mavenCentral() }
    dependencies { classpath 'com.android.tools.build:gradle:8.1.0' }
}
allprojects { repositories { google(); mavenCentral() } }
EOF

cat > app/build.gradle <<'EOF'
plugins { id 'com.android.application' }
android {
    namespace 'com.swill.overlay'
    compileSdk 34
    defaultConfig {
        applicationId "com.swill.overlay"
        minSdk 26
        targetSdk 34
        versionCode 7
        versionName "7.0"
    }
    buildTypes { release { minifyEnabled false } }
}
dependencies {
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.core:core:1.12.0'
    implementation 'com.google.android.material:material:1.11.0'
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <application android:label="SWILL" android:theme="@style/Theme.Swill" android:icon="@drawable/ic_launcher">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <service android:name=".OverlayService" android:foregroundServiceType="mediaProjection" android:exported="false"/>
        <service android:name=".AutoAimEngine" android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE" android:exported="true">
            <intent-filter><action android:name="android.accessibilityservice.AccessibilityService"/></intent-filter>
            <meta-data android:name="android.accessibilityservice" android:resource="@xml/accessibility_service_config"/>
        </service>
    </application>
</manifest>
EOF

cat > app/src/main/res/values/themes.xml <<'EOF'
<resources>
    <style name="Theme.Swill" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="colorPrimary">#00E5FF</item>
        <item name="colorPrimaryVariant">#00B8D4</item>
        <item name="colorOnPrimary">#000000</item>
        <item name="colorSecondary">#FF4081</item>
        <item name="android:windowBackground">#070A0F</item>
        <item name="android:statusBarColor">#070A0F</item>
        <item name="android:navigationBarColor">#070A0F</item>
    </style>
</resources>
EOF

cat > app/src/main/res/values/strings.xml <<'EOF'
<resources>
    <string name="app_name">SWILL</string>
</resources>
EOF

cat > app/src/main/res/drawable/ic_launcher.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#070A0F" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#00E5FF" android:pathData="M30,74 L54,26 L78,74 L66,74 L54,48 L42,74 Z"/>
    <path android:fillColor="#FF4081" android:pathData="M46,62h16v6h-16z"/>
</vector>
EOF

cat > app/src/main/res/xml/accessibility_service_config.xml <<'EOF'
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:notificationTimeout="100"
    android:canPerformGestures="true"
    android:canRetrieveWindowContent="true"/>
EOF

cat > app/src/main/res/layout/activity_main.xml <<'EOF'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:orientation="vertical" android:layout_width="match_parent"
    android:layout_height="match_parent" android:background="#070A0F">

    <LinearLayout android:orientation="horizontal" android:padding="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">
        <TextView android:text="SWILL" android:textColor="#00E5FF"
            android:textSize="28sp" android:textStyle="bold"
            android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1"/>
        <TextView android:id="@+id/tvVersion" android:text="v7.0"
            android:textColor="#4A5A6A" android:textSize="12sp"
            android:layout_gravity="center_vertical"
            android:layout_width="wrap_content" android:layout_height="wrap_content"/>
    </LinearLayout>

    <com.google.android.material.tabs.TabLayout android:id="@+id/tabs"
        android:background="#0E141C" app:tabTextColor="#7A8A99"
        app:tabSelectedTextColor="#00E5FF" app:tabIndicatorColor="#00E5FF"
        android:layout_width="match_parent" android:layout_height="wrap_content"/>

    <FrameLayout android:id="@+id/content" android:layout_width="match_parent"
        android:layout_height="0dp" android:layout_weight="1"/>

    <LinearLayout android:orientation="horizontal" android:padding="12dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">
        <Button android:id="@+id/btnStart" android:text="СТАРТ"
            android:textColor="#000000" android:backgroundTint="#00E5FF"
            android:layout_width="0dp" android:layout_height="52dp" android:layout_weight="1"
            android:layout_marginEnd="8dp"/>
        <Button android:id="@+id/btnStop" android:text="СТОП"
            android:textColor="#FFFFFF" android:backgroundTint="#FF4081"
            android:layout_width="0dp" android:layout_height="52dp" android:layout_weight="1"/>
    </LinearLayout>
</LinearLayout>
EOF

cat > app/src/main/res/layout/tab_home.xml <<'EOF'
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:fillViewport="true">
    <LinearLayout android:orientation="vertical" android:padding="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent" android:layout_height="wrap_content"
            android:layout_marginBottom="12dp" app:cardBackgroundColor="#0E141C"
            app:cardCornerRadius="18dp" app:cardElevation="0dp"
            app:strokeColor="#1A2530" app:strokeWidth="1dp">
            <LinearLayout android:orientation="vertical" android:padding="16dp"
                android:layout_width="match_parent" android:layout_height="wrap_content">
                <TextView android:text="СТАТУС" android:textColor="#00E5FF"
                    android:textSize="12sp" android:textStyle="bold"
                    android:layout_marginBottom="8dp"
                    android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvOverlay" android:text="Оверлей: нет"
                    android:textColor="#FFFFFF" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvAccess" android:text="Accessibility: нет"
                    android:textColor="#FFFFFF" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvCapture" android:text="Захват: нет"
                    android:textColor="#FFFFFF" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvProfileNow" android:text="Профиль: Тренировка"
                    android:textColor="#FFFFFF" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent" android:layout_height="wrap_content"
            android:layout_marginBottom="12dp" app:cardBackgroundColor="#0E141C"
            app:cardCornerRadius="18dp" app:cardElevation="0dp"
            app:strokeColor="#1A2530" app:strokeWidth="1dp">
            <LinearLayout android:orientation="vertical" android:padding="16dp"
                android:layout_width="match_parent" android:layout_height="wrap_content">
                <TextView android:text="ПРОФИЛЬ" android:textColor="#00E5FF"
                    android:textSize="12sp" android:textStyle="bold"
                    android:layout_marginBottom="8dp"
                    android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <RadioGroup android:id="@+id/rgProfile" android:orientation="vertical"
                    android:layout_width="match_parent" android:layout_height="wrap_content">
                    <RadioButton android:id="@+id/rbTrain" android:text="Тренировка — всё включено"
                        android:textColor="#FFFFFF" android:checked="true"
                        android:layout_width="match_parent" android:layout_height="wrap_content"/>
                    <RadioButton android:id="@+id/rbNormal" android:text="Обычные — всё включено"
                        android:textColor="#FFFFFF"
                        android:layout_width="match_parent" android:layout_height="wrap_content"/>
                    <RadioButton android:id="@+id/rbRanked" android:text="Ранкед — авто-стоп, авто-игра выкл."
                        android:textColor="#FF4081"
                        android:layout_width="match_parent" android:layout_height="wrap_content"/>
                    <RadioButton android:id="@+id/rbShowdown" android:text="Шоудаун — авто-стоп, авто-игра выкл."
                        android:textColor="#FF4081"
                        android:layout_width="match_parent" android:layout_height="wrap_content"/>
                </RadioGroup>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
    </LinearLayout>
</ScrollView>
EOF

cat > app/src/main/res/layout/tab_func.xml <<'EOF'
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:fillViewport="true">
    <LinearLayout android:orientation="vertical" android:padding="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">
        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent" android:layout_height="wrap_content"
            app:cardBackgroundColor="#0E141C" app:cardCornerRadius="18dp"
            app:cardElevation="0dp" app:strokeColor="#1A2530" app:strokeWidth="1dp">
            <LinearLayout android:orientation="vertical" android:padding="16dp"
                android:layout_width="match_parent" android:layout_height="wrap_content">
                <CheckBox android:id="@+id/cbAim" android:text="Авто-аим"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbPredict" android:text="Предиктивный аим (упреждение)"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbDodge" android:text="Авто-додж"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbSuper" android:text="Авто-супер"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbAuto" android:text="Авто-игра (только тренировка/обычные)"
                    android:textColor="#FFFFFF"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbHuman" android:text="Человеческое поведение"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbGlow" android:text="Подсветка противников"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbRadar" android:text="Радар"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <CheckBox android:id="@+id/cbArrows" android:text="Стрелки к врагам"
                    android:textColor="#FFFFFF" android:checked="true"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
    </LinearLayout>
</ScrollView>
EOF

cat > app/src/main/res/layout/tab_tune.xml <<'EOF'
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:fillViewport="true">
    <LinearLayout android:orientation="vertical" android:padding="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">
        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent" android:layout_height="wrap_content"
            app:cardBackgroundColor="#0E141C" app:cardCornerRadius="18dp"
            app:cardElevation="0dp" app:strokeColor="#1A2530" app:strokeWidth="1dp">
            <LinearLayout android:orientation="vertical" android:padding="16dp"
                android:layout_width="match_parent" android:layout_height="wrap_content">
                <TextView android:id="@+id/tvFreq" android:text="Частота: 120 мс"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbFreq" android:max="300" android:progress="120"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvJitter" android:text="Джиттер: 6 px"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbJitter" android:max="20" android:progress="6"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvFov" android:text="Радиус аима: 150 px"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbFov" android:max="400" android:progress="150"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvGlow" android:text="Яркость подсветки: 50%"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbGlow" android:max="100" android:progress="50"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvDodge" android:text="Чувств. доджа: 50%"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbDodge" android:max="100" android:progress="50"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
                <TextView android:id="@+id/tvPredict" android:text="Упреждение: 120 мс"
                    android:textColor="#7A8A99" android:layout_width="wrap_content" android:layout_height="wrap_content"/>
                <SeekBar android:id="@+id/sbPredict" android:max="300" android:progress="120"
                    android:layout_width="match_parent" android:layout_height="wrap_content"/>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
    </LinearLayout>
</ScrollView>
EOF

cat > app/src/main/res/layout/tab_about.xml <<'EOF'
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:fillViewport="true">
    <LinearLayout android:orientation="vertical" android:padding="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content">
        <TextView android:text="SWILL v7.0"
            android:textColor="#00E5FF" android:textSize="20sp" android:textStyle="bold"
            android:layout_width="wrap_content" android:layout_height="wrap_content"/>
        <TextView android:text="Клиентский ассистент ввода для Brawl Stars.\n\nРаботает поверх игры через MediaProjection + AccessibilityService. Не изменяет серверную логику: урон, HP и кулдауны считает сервер.\n\nФункции: авто-аим, предиктивный аим по видимым целям, авто-додж, авто-супер, авто-игра (только тренировка/обычные), подсветка врагов, радар, стрелки к врагам, человеческое поведение, авто-стоп в ранкеде и шоудауне.\n\nЗащита: рандомизация таймингов, джиттер, лимит частоты, авто-стоп при потере захвата, принудительное отключение авто-игры в соревновательных режимах.\n\nВХ невидимых врагов и изменение камеры игры невозможны на клиенте — сервер не отдаёт скрытые позиции.\n\nИспользуй ответственно."
            android:textColor="#7A8A99" android:textSize="13sp" android:lineSpacingExtra="4dp"
            android:layout_width="match_parent" android:layout_height="wrap_content"/>
    </LinearLayout>
</ScrollView>
EOF

cat > app/src/main/java/com/swill/overlay/Config.java <<'EOF'
package com.swill.overlay;
public class Config {
    public static volatile boolean running = false;
    public static volatile int minDelayMs = 120, maxDelayMs = 220, jitterPx = 6;
    public static volatile int aimFov = 150;
    public static volatile int glowBrightness = 50;
    public static volatile int dodgeSensitivity = 50;
    public static volatile int predictMs = 120;
    public static volatile boolean autoAim = true, autoDodge = true, autoSuper = true;
    public static volatile boolean autoPlay = false, humanMode = true;
    public static volatile boolean enemyGlow = true, radar = true, arrows = true;
    public static volatile boolean predict = true;
    public static volatile String profile = "train";
}
EOF

cat > app/src/main/java/com/swill/overlay/ScreenCapture.java <<'EOF'
package com.swill.overlay;
import android.content.Context; import android.content.Intent;
import android.graphics.Bitmap; import android.graphics.PixelFormat;
import android.hardware.display.*; import android.media.Image; import android.media.ImageReader;
import android.media.projection.*; import android.os.*; import android.util.D
