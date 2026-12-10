# Merxsell — Fintech Workspace

Aplicación móvil multiplataforma desarrollada en **Flutter** para la gestión inteligente de suscripciones digitales, división de gastos compartidos y alertas tempranas de cobro. Integra autenticación segura con respaldo biométrico, persistencia en tiempo real en la nube mediante **Cloud Firestore**, notificaciones push y locales asíncronas con **Firebase Cloud Messaging (FCM)** e internacionalización dinámica (**ES / EN**).

---

## Tabla de Contenidos

1. [Arquitectura del Software y Decisiones Técnicas](#arquitectura-del-software-y-decisiones-técnicas)
2. [Diagramas del Sistema](#diagramas-del-sistema)
3. [Estructura de la Base de Datos (NoSQL — Cloud Firestore)](#estructura-de-la-base-de-datos-nosql--cloud-firestore)
4. [Matriz de Endpoints y Servicios Consumidos](#matriz-de-endpoints-y-servicios-consumidos)
5. [Documentación de Servicios Internos](#documentación-de-servicios-internos)
6. [Internacionalización (i18n)](#internacionalización-i18n)
7. [Estructura del Proyecto](#estructura-del-proyecto)
8. [Configuración del Entorno y Ejecución](#configuración-del-entorno-y-ejecución)
9. [Presentación del Software](#presentación-del-software)

---

## Arquitectura del Software y Decisiones Técnicas

Merxsell implementa el patrón arquitectónico **MVVM (Model–View–ViewModel)** con inyección de dependencias y manejo de estado reactivo mediante **`Provider`**:

* **Framework (Flutter + Dart):** Compilación nativa a 60+ FPS desde una única base de código, utilizando **Material 3** con soporte automático para tema claro/oscuro (`ThemeMode.system`).
* **Separación de responsabilidades (MVVM):**
  * **View (`lib/ui/`):** Widgets declarativos sin lógica de negocio directa; reaccionan a cambios de estado a través de `context.watch` y despachan acciones mediante `context.read`.
  * **ViewModel (`lib/viewmodels/`):** `AuthViewModel`, `SubscriptionViewModel` y `LocaleViewModel` encapsulan el estado de sesión, streams de Firestore, control de errores y configuración de idioma.
  * **Model (`lib/domain/models/`):** Clases inmutables (como `Subscription`) que protegen la integridad de los cálculos financieros (`costPerPerson`, `daysUntilBilling`).
  * **Services (`lib/services/`):** Capa desacoplada que abstrae los SDKs de Firebase, el hardware biométrico, las notificaciones locales y la interoperabilidad del sistema operativo.
* **Navegación Master–Detail:** Transiciones tipadas en memoria desde `MasterListScreen` hacia `SubscriptionDetailScreen` con animaciones `Hero` sobre los logotipos de cada servicio.
* **Control estricto de modo offline:** Antes de ejecutar escrituras críticas en Firestore, se verifica conectividad real mediante `InternetAddress.lookup` para evitar encolamientos silenciosos de operaciones locales sin confirmación del servidor.

---

## Diagramas del Sistema

### 1. Arquitectura MVVM y Capas

```mermaid
flowchart TB
    subgraph UI["Capa de Presentación (Views / Widgets)"]
        RS["RootScreen"]
        LS["LoginScreen"]
        ML["MasterListScreen"]
        SD["SubscriptionDetailScreen"]
        AS["AddSubscriptionScreen"]
        ES["EvaluationScreen"]
        LT["LanguageToggleButton (ES / EN)"]
    end

    subgraph VM["Capa de Estado (ViewModels - Provider)"]
        AVM["AuthViewModel"]
        SVM["SubscriptionViewModel"]
        LVM["LocaleViewModel"]
    end

    subgraph SRV["Capa de Servicios (lib/services)"]
        AUTH["AuthService\n(Firebase Auth + Google + LocalAuth)"]
        FSS["FirestoreSubscriptionService\n(Cloud Firestore + Net Check)"]
        NOTIF["NotificationService\n(FCM + Local Notifications)"]
        INTEROP["DeviceInteropService\n(Share Plus + URL Launcher)"]
    end

    subgraph EXT["Servicios Externos y Hardware"]
        FBA[("Firebase Auth &\nGoogle OAuth")]
        FDB[("Cloud Firestore\n(NoSQL)")]
        FCM[("Firebase Cloud\nMessaging")]
        HW["Biometría / Bandeja OS /\nShare Sheet"]
    end

    UI <--> VM
    AVM --> AUTH
    SVM --> FSS
    SVM --> NOTIF
    SD --> INTEROP
    ES --> INTEROP

    AUTH <--> FBA
    AUTH <--> HW
    FSS <--> FDB
    NOTIF <--> FCM
    NOTIF <--> FDB
    NOTIF --> HW
    INTEROP --> HW
```

### 2. Flujo de Autenticación, Sincronización y Notificaciones Push

```mermaid
sequenceDiagram
    actor U as Usuario
    participant App as Merxsell (UI + ViewModels)
    participant Auth as Firebase Auth / Biometría
    participant DB as Cloud Firestore
    participant FCM as Firebase Cloud Messaging
    participant Local as Local Notifications

    U->>App: Abre la aplicación
    App->>Auth: checkExistingSession()
    alt Sesión previa encontrada
        App->>U: Solicita huella (local_auth) o acceso directo
        U->>Auth: Autenticación exitosa (uid)
    else Sin sesión
        U->>Auth: Login con Correo o Google Sign-In
        Auth-->>App: Usuario autenticado (uid)
    end

    App->>FCM: register() / onRegistered
    FCM-->>App: fcmToken del dispositivo
    App->>DB: set users/{uid} { fcmToken, fcmUpdatedAt }

    App->>DB: Suscripción a Stream users/{uid}/subscriptions
    DB-->>App: Lista reactiva de suscripciones
    App->>Local: notifyUpcomingBillings() si daysUntilBilling <= 3
    Local-->>U: Notificación local (canal merxsell_billing_channel)

    Note over FCM,U: Envío remoto desde servidor o Firebase Console
    FCM-->>App: RemoteMessage (Foreground / Background / Terminated)
    App->>Local: showLocalNotification() en primer plano
    Local-->>U: Alerta push en bandeja del sistema
```

---

## Estructura de la Base de Datos (NoSQL — Cloud Firestore)

La persistencia se diseñó bajo un **modelo documental jerárquico en Cloud Firestore**, aislando los datos financieros por usuario mediante subcolecciones anidadas bajo su identificador único (`uid`).

### Diagrama de Entidades Documentales

```mermaid
erDiagram
    USERS ||--o{ SUBSCRIPTIONS : "contiene subcoleccion"

    USERS {
        string uid PK "ID de Firebase Auth"
        string fcmToken "Token de registro push FCM"
        timestamp fcmUpdatedAt "Ultima actualizacion del token"
        boolean hasSeededMocks "Flag de inicializacion de datos base"
    }

    SUBSCRIPTIONS {
        string id PK "Identificador unico (ej. sub_17338...)"
        string name "Nombre del servicio (ej. Spotify Familiar)"
        int monthlyCost "Costo mensual total en CLP"
        timestamp nextBillingDate "Fecha del proximo cobro"
        string logoAssetPath "Ruta local del recurso grafico"
        array sharedWith "Lista de nombres con quienes se divide el costo"
    }
```

### Esquema de Rutas y Campos

#### Colección raíz: `users/{uid}`
| Campo | Tipo Firestore | Descripción |
| :--- | :--- | :--- |
| `fcmToken` | `String` | Token único asignado por FCM al dispositivo para el envío dirigido de notificaciones push. |
| `fcmUpdatedAt` | `Timestamp` | Marca de tiempo del servidor (`FieldValue.serverTimestamp()`) de la última sincronización del token. |
| `hasSeededMocks` | `Boolean` | Bandera de control que garantiza que la carga inicial de suscripciones de ejemplo se ejecute una sola vez por cuenta nueva. |

#### Subcolección: `users/{uid}/subscriptions/{subscriptionId}`
| Campo | Tipo Firestore | Descripción |
| :--- | :--- | :--- |
| `id` | `String` | Identificador del documento y clave única de UI/notificaciones. |
| `name` | `String` | Nombre comercial de la suscripción. |
| `monthlyCost` | `Number (int)` | Monto mensual en pesos chilenos (CLP). |
| `nextBillingDate` | `Timestamp` | Fecha programada del próximo cargo; permite calcular `daysUntilBilling` en el dominio. |
| `logoAssetPath` | `String` | Ruta relativa del ícono en `assets/images/`. |
| `sharedWith` | `Array<String>` | Integrantes adicionales con los que se prorratea el pago (`costPerPerson = monthlyCost / (sharedWith.length + 1)`). |

### Reglas de Seguridad (Firestore Security Rules)

El acceso está restringido estrictamente al propietario autenticado del documento (`uid`), bloqueando lecturas o escrituras cruzadas entre usuarios:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /subscriptions/{subscriptionId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## Matriz de Endpoints y Servicios Consumidos

Merxsell consume servicios administrados de Google Cloud / Firebase mediante sus SDKs oficiales sobre canales cifrados (**HTTPS/TLS** y **gRPC**), complementados con verificación DNS nativa y APIs del sistema operativo:

| Servicio / Proveedor | Endpoint / Canal Base | Operaciones Consumidas | Autenticación | Uso en Merxsell |
| :--- | :--- | :--- | :--- | :--- |
| **Firebase Authentication** | `identitytoolkit.googleapis.com/v1/accounts:*` (vía `firebase_auth`) | `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `sendPasswordResetEmail`, `signInWithCredential`, `signOut` | API Key de proyecto + ID Token JWT | Registro, login con correo/contraseña, recuperación de clave y persistencia de sesión. |
| **Google Sign-In (OAuth 2.0)** | `accounts.google.com` / Google Play Services (vía `google_sign_in`) | Obtención de `idToken` y `accessToken` federados | OAuth 2.0 (SHA-1 + `google-services.json`) | Inicio de sesión rápido con cuenta de Google vinculado a Firebase Auth. |
| **Cloud Firestore** | `firestore.googleapis.com` (gRPC bidireccional vía `cloud_firestore`) | `snapshots()` (Stream), `get()`, `set(..., merge: true)`, `delete()` en `users/{uid}` y `subscriptions` | Firebase Auth Bearer JWT + Security Rules | Lectura reactiva en tiempo real, CRUD de suscripciones, flag `hasSeededMocks` y almacenamiento de `fcmToken`. |
| **Firebase Cloud Messaging (FCM)** | `fcm.googleapis.com` / `fcmregistrations.googleapis.com` (vía `firebase_messaging`) | `requestPermission()`, `register()`, `onRegistered`, `onMessage`, `onMessageOpenedApp`, `getInitialMessage()`, `onBackgroundMessage` | Installation ID + Sender ID + `google-services.json` | Registro de token del dispositivo y recepción de notificaciones push en primer plano, segundo plano y app cerrada. |
| **Verificación de Conectividad DNS** | Resolución DNS nativa (`InternetAddress.lookup`) | Consulta de disponibilidad de red previa a escritura | N/A (Capa de red local) | Previene escrituras optimistas en caché offline sin confirmación real en Firestore. |
| **APIs Nativas del Dispositivo** | OS BiometricPrompt, NotificationManager, Share Intent | `local_auth`, `flutter_local_notifications`, `flutter_secure_storage`, `share_plus`, `url_launcher` | Permisos nativos (`POST_NOTIFICATIONS`, biometría) | Desbloqueo por huella, alertas locales en canal de alta prioridad y envío de cobros/encuestas por apps externas. |

---

## Documentación de Servicios Internos

### 1. `AuthService` (`lib/services/auth_service.dart`)
* Centraliza la autenticación mediante correo electrónico, recuperación de contraseñas y OAuth con Google.
* Integra `local_auth` y `flutter_secure_storage` para ofrecer un flujo de **desbloqueo rápido por huella dactilar** cuando existe una sesión activa en el dispositivo, con alternativa de acceso directo si el dispositivo no posee biometría configurada.

### 2. `FirestoreSubscriptionService` (`lib/services/firestore_subscription_service.dart`)
* Administra las operaciones CRUD contra `users/{uid}/subscriptions`.
* Expone un `Stream<List<Subscription>>` ordenado que alimenta en tiempo real a `SubscriptionViewModel`.
* Controla el sembrado único de datos de prueba consultando el flag `hasSeededMocks` en `users/{uid}` para evitar duplicaciones al reabrir la app o cambiar de dispositivo.
* Valida conectividad real con `InternetAddress.lookup` antes de mutar documentos, informando errores controlados a la UI cuando el dispositivo está sin conexión.

### 3. `NotificationService` (`lib/services/notification_service.dart`)
* **Inicialización y permisos:** Solicita permisos de notificación (`POST_NOTIFICATIONS` en Android 13+) y registra el canal nativo de alta prioridad **`merxsell_billing_channel`** (*Alertas y Cobros Merxsell*).
* **Sincronización de Token (`syncUserToken`):** Escucha el registro/rotación de tokens FCM y persiste `fcmToken` junto a `fcmUpdatedAt` en `users/{uid}` para habilitar campañas y notificaciones dirigidas desde Firebase Console o Cloud Functions.
* **Manejo de 3 estados de aplicación:**
  * *Primer plano:* Intercepta `FirebaseMessaging.onMessage` y delega el renderizado visual a `flutter_local_notifications`.
  * *Segundo plano:* Procesado por el handler de nivel superior `firebaseMessagingBackgroundHandler` anotado con `@pragma('vm:entry-point')` y manejado al abrir con `onMessageOpenedApp`.
  * *App cerrada:* Captura el payload de arranque mediante `getInitialMessage()`.
* **Alertas proactivas de cobro (`notifyUpcomingBillings`):** Evalúa las suscripciones sincronizadas y dispara una notificación local única por sesión para aquellas con `daysUntilBilling <= 3` (diferenciando *hoy*, *mañana* o *en X días*).

### 4. `DeviceInteropService` (`lib/services/device_interop_service.dart`)
* Encapsula `share_plus` y `url_launcher` para compartir montos prorrateados desde `SubscriptionDetailScreen` y enviar el reporte de evaluación desde `EvaluationScreen` hacia WhatsApp, correo u otras aplicaciones instaladas.

---

## Internacionalización (i18n)

La interfaz soporta completamente **Español (`es`)** e **Inglés (`en`)** mediante la infraestructura oficial de Flutter (`flutter_localizations` + `gen-l10n`):

* **Configuración:** Definida en `l10n.yaml`, generando `lib/l10n/app_localizations.dart` a partir de las plantillas `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`.
* **Cambio dinámico en tiempo real:** `LocaleViewModel` detecta el idioma inicial del sistema y expone el cambio en vivo mediante el componente **`LanguageToggleButton` (`ES | EN`)**, disponible en `LoginScreen`, `MasterListScreen` y `EvaluationScreen`.
* **Localización de componentes nativos y encuestas:** Al alternar el idioma se actualizan tanto los textos de la app como los widgets nativos (`showDatePicker`) y la carga dinámica de la encuesta (`assets/dataFold/evaluation.json` y `assets/dataFold/evaluation_en.json`), preservando las calificaciones marcadas por el usuario. El contenido dinámico proveniente de Firestore mantiene los datos originales ingresados por el usuario.

---

## Estructura del Proyecto

```text
fintech_workspace/
├── android/                        # Configuración nativa Android (Manifest, Gradle, FCM)
├── assets/
│   ├── dataFold/
│   │   ├── evaluation.json         # Encuesta de evaluación (Español)
│   │   └── evaluation_en.json      # Encuesta de evaluación (Inglés)
│   └── images/                     # Logos de servicios e ilustraciones
├── lib/
│   ├── domain/
│   │   └── models/
│   │       └── subscription.dart   # Entidad inmutable y lógica de dominio
│   ├── l10n/
│   │   ├── app_es.arb              # Diccionario base (Español)
│   │   ├── app_en.arb              # Diccionario traducido (Inglés)
│   │   └── app_localizations*.dart # Clases autogeneradas por gen-l10n
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── device_interop_service.dart
│   │   ├── firestore_subscription_service.dart
│   │   └── notification_service.dart
│   ├── ui/
│   │   ├── screens/
│   │   │   ├── add_subscription_screen.dart
│   │   │   ├── evaluation_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── master_list_screen.dart
│   │   │   ├── root_screen.dart
│   │   │   └── subscription_detail_screen.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart      # Tema Material 3 (Claro / Oscuro)
│   │   └── widgets/
│   │       ├── language_toggle_button.dart
│   │       └── subscription_card.dart
│   ├── viewmodels/
│   │   ├── auth_viewmodel.dart
│   │   ├── locale_viewmodel.dart
│   │   └── subscription_viewmodel.dart
│   ├── firebase_options.dart       # Configuración FlutterFire
│   └── main.dart                   # Punto de entrada, MultiProvider y FCM init
├── l10n.yaml                       # Configuración del generador de traducciones
└── pubspec.yaml                    # Dependencias y recursos
```

---

## Configuración del Entorno y Ejecución

### Requisitos Técnicos (Android)
* **Dart SDK:** `^3.13.2`
* **Java:** JDK 17
* **Android SDK:** `compileSdk = 37`
* **Gradle / AGP / Kotlin:** Gradle `9.5.0` · Android Gradle Plugin `9.3.1` · Kotlin `2.4.20`
* **Firebase:** Archivo `android/app/google-services.json` y `lib/firebase_options.dart` configurados en el proyecto de Firebase con Authentication, Cloud Firestore y Cloud Messaging habilitados.

### Metadatos requeridos en `AndroidManifest.xml`
Para el funcionamiento de FCM y el canal de notificaciones en segundo plano, `android/app/src/main/AndroidManifest.xml` declara:

```xml
<meta-data
    android:name="com.google.firebase.messaging.default_notification_channel_id"
    android:value="merxsell_billing_channel" />
<meta-data
    android:name="firebase_messaging_installation_id_enabled"
    android:value="true" />
```

### Instalación y Ejecución Local

```powershell
# 1. Instalar dependencias
flutter pub get

# 2. Generar archivos de internacionalización (ES / EN)
flutter gen-l10n

# 3. Verificar análisis estático
flutter analyze

# 4. Ejecutar en dispositivo o emulador Android
flutter run
```

---

## Presentación del Software

* **Video demostrativo:** https://youtu.be/E9ej37vqKrg
