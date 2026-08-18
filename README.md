# Endless Learn 🔁

App personal de estudio con preguntas de opción múltiple, hecha en Flutter. Pega un JSON de preguntas (generado por una IA o escrito a mano), y empieza a estudiar de inmediato: pregunta → respuesta → evaluación inmediata → siguiente. Sin exámenes, sin bloqueos, con acceso rápido a un recurso de aprendizaje en cada pregunta.

Optimizada visualmente para Samsung Galaxy S24 Ultra (pantalla AMOLED, tema oscuro por defecto), totalmente responsive para cualquier otro Android.

## Funcionalidades

- Inicio directo en una pregunta (si ya tienes un banco guardado, no hay pantallas intermedias).
- Opción múltiple con 2 a 6 respuestas (pensado para ~5), evaluación inmediata con color y check/cross.
- Botón **Pasar** para saltar una pregunta sin responder.
- Botón **Aprender** que abre el `learning_url` de la pregunta, disponible tanto si acertaste, fallaste o pasaste.
- Filtro por categorías (`tags`) desde el banco cargado.
- Contador de aciertos/errores de la sesión.
- Scroll con barra visible cuando la pregunta u opciones no caben en pantalla.
- Pantalla de carga: pegar JSON, "agregar" o "reemplazar" el banco, prompt listo para copiar y pedirle preguntas a una IA, y botón para probar con preguntas de ejemplo.
- Todo se guarda localmente en el dispositivo (no requiere backend ni internet para estudiar).

## Formato del JSON de preguntas

```json
[
  {
    "id": 1,
    "question": "¿Cuál es la capital de Francia?",
    "options": ["Madrid", "París", "Roma", "Berlín", "Lisboa"],
    "correct_answer": "París",
    "learning_url": "https://es.wikipedia.org/wiki/Par%C3%ADs",
    "tags": ["geografía", "capitales"]
  }
]
```

- `options`: 2 a 6 respuestas. `correct_answer` debe coincidir **exactamente** con una de ellas.
- `learning_url`: opcional, pero sin él no aparecerá el botón "Aprender" en esa pregunta.
- `tags`: opcional, se usa para el filtro por categoría.

El prompt listo para pedirle este formato a una IA está integrado en la app (pantalla "Cargar preguntas") y también en `assets/data/ai_prompt.txt`.

## Estructura del proyecto

```
lib/
  models/question.dart          Modelo de datos + validación
  services/storage_service.dart Persistencia local (SharedPreferences)
  services/question_repository.dart  Selección aleatoria y filtrado por tag
  state/quiz_controller.dart    Estado central de la app (ChangeNotifier)
  theme/app_theme.dart          Paleta y tipografía minimalista (claro/oscuro)
  screens/quiz_screen.dart      Pantalla principal del quiz
  screens/load_screen.dart      Pantalla de carga/administración del banco
  widgets/                      OptionTile, StatsBadge, TagFilterSheet
assets/
  data/ai_prompt.txt            Prompt para generar preguntas con IA
  data/sample_questions.json    Banco de ejemplo
  icon/                         Logo (SVG + PNG) para el ícono de la app
```

---

## Cómo instalarla en tu Samsung Galaxy S24 Ultra

Este proyecto trae listo todo el código Dart (`lib/`), `pubspec.yaml`, los assets y el logo. Le falta el "andamiaje" nativo de Android (carpeta `android/`), que Flutter genera automáticamente en tu máquina — no se incluye a mano en el repo por ser código generado y específico de tu entorno.

### 1. Instalar Flutter (una sola vez)

1. Descarga el SDK desde la guía oficial: https://docs.flutter.dev/get-started/install/windows
2. Agrega `flutter\bin` a tu PATH.
3. Instala **Android Studio** (te da el Android SDK y `adb`, que Flutter necesita aunque programes con VS Code).
4. Verifica que todo esté en orden:

   ```powershell
   flutter doctor
   ```

   Resuelve lo que marque en rojo (licencias de Android: `flutter doctor --android-licenses`).

### 2. Generar el andamiaje nativo dentro del proyecto

Abre PowerShell en la carpeta del proyecto:

```powershell
cd "E:\ESCOLAR\PROJECTS\Preguntas_sin_fin_estudio"
flutter create . --platforms=android --org com.axel
```

Esto añade la carpeta `android/` sin tocar tu `lib/`, `pubspec.yaml` ni `assets/`, porque ya existen.

### 3. Instalar dependencias y generar el ícono

```powershell
flutter pub get
dart run flutter_launcher_icons
```

El segundo comando toma `assets/icon/app_icon_1024.png` y `app_icon_foreground_1024.png` y genera automáticamente todos los tamaños de ícono (incluyendo el ícono adaptativo de Android) dentro de `android/app/src/main/res`.

### 4. Instalarla en tu celular

**Opción rápida (recomendada): por cable, con `flutter run`**

1. En el S24 Ultra: *Ajustes → Acerca del teléfono → Información de software* → toca 7 veces "Número de compilación" para activar **Opciones de desarrollador**.
2. *Ajustes → Opciones de desarrollador* → activa **Depuración USB**.
3. Conecta el celular a tu PC con cable y acepta el mensaje de "Permitir depuración USB".
4. En PowerShell, dentro del proyecto:

   ```powershell
   flutter devices
   flutter run --release
   ```

   Esto compila e instala la app directo en tu celular, ya lista para usar.

**Opción alterna: generar el APK e instalarlo manualmente**

```powershell
flutter build apk --release
```

El archivo queda en `build\app\outputs\flutter-apk\app-release.apk`. Pásalo a tu celular (cable, Drive, WhatsApp, etc.), ábrelo desde el explorador de archivos y, si te lo pide, habilita "Instalar apps desconocidas" para esa app.

### 5. (Opcional) Depuración inalámbrica

Si no quieres cable: *Opciones de desarrollador → Depuración inalámbrica*, y usa `adb pair` / `flutter run` según la guía oficial: https://docs.flutter.dev/tools/vs-code (sección wireless debugging).

---

## Sobre los commits de este repositorio

Preparé todo el código en tu carpeta local, pero **no hice commits ni push por ti**: esta sesión no tiene forma de ejecutar `git` ni acceso a red sobre tu equipo local (solo puede leer/escribir archivos ahí), así que los commits quedan 100% a tu nombre, tal como pediste. Cuando quieras subir esta primera versión:

```powershell
cd "E:\ESCOLAR\PROJECTS\Preguntas_sin_fin_estudio"
git add .
git commit -m "Primera version de Endless Learn: quiz app con Flutter"
git push origin main
```

(El remoto `origin` ya apunta a tu repo `AxelUriel1105/Endless-Learn` y la rama `main` ya está enlazada, así que con eso basta.)

## Ideas para después (no implementadas)

- Sincronizar el banco de preguntas entre dispositivos (hoy es 100% local).
- Historial/estadísticas por categoría en vez de solo la sesión actual.
- Modo "solo falladas" para repasar las que has errado.
