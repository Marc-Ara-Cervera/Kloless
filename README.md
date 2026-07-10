<div align="center">
  <h1>Caloget 🍏🔍</h1>
  <p><strong>Tu detective nutricional de bolsillo impulsado por Inteligencia Artificial</strong></p>
  
  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Google_ML_Kit-4285F4?style=flat-square&logo=google&logoColor=white" alt="Google ML Kit" />
    <img src="https://img.shields.io/badge/AI_Powered-FF6F00?style=flat-square&logo=openai&logoColor=white" alt="AI Powered" />
  </p>
</div>

---

## 📖 Sobre el Proyecto

**Caloget** (concebida originalmente como Kloless) es una aplicación móvil desarrollada en Flutter diseñada para ayudarte a entender exactamente qué estás comiendo. Con un enfoque amigable y visual, la app te permite escanear códigos de barras o listas de ingredientes directamente en el supermercado y utiliza Inteligencia Artificial para analizar su composición en segundos.

¿Qué hace exactamente? Te alerta sobre ingredientes ultraprocesados, excesos de azúcar, grasas problemáticas y, lo más importante, detecta posibles alérgenos para proteger tu salud. Además, te recomienda alternativas más saludables disponibles en tu supermercado favorito.

## 🎯 Nuestro Objetivo

Buscamos **democratizar la nutrición y la salud**. Queremos que cualquier persona, sin importar sus conocimientos técnicos o nutricionales, pueda tomar decisiones informadas a la hora de hacer la compra. El objetivo es que cuidar de tu familia y respetar tus restricciones alimentarias sea un proceso sencillo, rápido y libre de estrés.

## ✨ Características Principales

* 📸 **Escaneo Inteligente:** Reconocimiento de texto (OCR) y lectura de códigos de barras integrados gracias a Google ML Kit.
* 🤖 **Análisis Nutricional con IA:** Procesamiento avanzado del listado de ingredientes para evaluar su calidad y detectar elementos nocivos.
* 👤 **Perfil Biométrico Personalizado:** Cálculo de tu Metabolismo Basal (BMR) mediante la fórmula de Mifflin-St Jeor, integrando tu peso, altura, edad y objetivos para generar recomendaciones de IA hiper-personalizadas.
* ⚠️ **Alertas de Alérgenos:** Filtro de seguridad que te avisa de forma inmediata si un producto no es apto para tu dieta.
* 🎨 **Interfaz Moderna y Fluida:** Navegación amigable, uso de animaciones Lottie y un diseño limpio para una experiencia de usuario *premium*.

## 🛠️ Tecnologías y Arquitectura

* **Frontend:** [Flutter](https://flutter.dev/) (compatible con iOS y Android).
* **Gestor de Estado:** `Provider` para un flujo de datos reactivo y eficiente.
* **Almacenamiento Local:** `shared_preferences` para guardar el perfil y configuraciones del usuario.
* **Procesamiento de Imagen:** `google_mlkit_text_recognition` y `google_mlkit_barcode_scanning`.
* **Servicios IA:** Integración con DeepSeek API (necesitas tu propia API Key, configurable en los ajustes de la app). Sin API Key, la app usa un evaluador local básico.

## 🚀 Cómo Empezar (Instalación Local)

Si eres desarrollador y quieres probar o contribuir a Caloget, sigue estos pasos:

1. **Clona este repositorio:**
   ```bash
   git clone https://github.com/tu-usuario/caloget.git
   ```
2. **Accede al directorio del proyecto:**
   ```bash
   cd caloget
   ```
3. **Obtén las dependencias de Flutter:**
   ```bash
   flutter pub get
   ```
4. **Ejecuta la aplicación** (asegúrate de tener un emulador abierto o un dispositivo conectado):
   ```bash
   flutter run
   ```

## 🤝 Contribuir

¡Las contribuciones son muy bienvenidas! Siendo un proyecto de código abierto, cualquier ayuda para mejorar la precisión de la IA, optimizar la UI, añadir soporte para más idiomas o corregir bugs es agradecida. Si tienes alguna idea, siéntete libre de hacer un *fork* del repositorio y abrir un *Pull Request*.

## 📄 Licencia

Este proyecto se distribuye bajo la licencia MIT. Siéntete libre de utilizarlo, modificarlo y compartirlo.
