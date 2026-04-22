# HomeFlow 🏠

**Aplicación de gestión inteligente del hogar** — desarrollada en Flutter.

## ✨ Funcionalidades

| Sección | Descripción |
|---|---|
| 🏠 **Dashboard** | Resumen del hogar: tareas, eventos, gastos, compra |
| ✅ **Tareas** | CRUD completo con prioridades, categorías y fechas límite |
| 🛒 **Compra** | Lista de la compra agrupada por categoría, con progreso |
| 🍽️ **Recetas** | Recetario familiar + batch cooking |
| 🧾 **Facturas** | Registro de gastos, facturas y mensualidades con filtro mensual |
| 🖊️ **Pizarra** | Pizarra táctil con lápiz, texto y borrador |
| 📅 **Calendario** | Eventos familiares + tareas integradas, añadir desde calendario |
| 📊 **Estadísticas** | Gráficos de gastos, tareas y categorías |

## 👥 Multi-usuario

- Perfiles personalizables (nombre + avatar emoji + color)
- Datos separados por perfil
- Al cerrar la app el usuario debe volver a iniciar sesión

## 📱 Instalación del APK

El APK se genera automáticamente en cada push a `main` mediante **GitHub Actions**.

1. Ve a la pestaña **Releases** en este repositorio
2. Descarga `HomeFlow.apk`
3. En tu Android: **Ajustes → Seguridad → Instalar aplicaciones desconocidas**
4. Instala el APK

## 🛠️ Desarrollo local

```bash
flutter pub get
flutter run
```

## 🏗️ Compilar APK localmente

```bash
flutter build apk --release
# El APK estará en: build/app/outputs/flutter-apk/
```

---

**Stack:** Flutter 3.x · Dart · SharedPreferences · Provider · table_calendar · fl_chart · Google Fonts
