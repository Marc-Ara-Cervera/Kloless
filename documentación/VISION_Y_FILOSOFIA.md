# Kloless: Visión y Filosofía del Proyecto

## 1. La Filosofía 🧠
Kloless nace de una premisa sencilla: **entender lo que comemos no debería requerir un título en nutrición**. Los supermercados están llenos de productos ultraprocesados con etiquetas engañosas e ingredientes incomprensibles. 

Nuestra filosofía se basa en la **transparencia, la empatía y la accesibilidad**:
- **Para todos:** No es una app exclusiva para deportistas de élite o fanáticos del fitness extremo. Es una herramienta familiar, pensada para madres y padres, personas con alergias (celiaquía, intolerancia a la lactosa, etc.) y cualquiera que busque comer más "comida real".
- **Lenguaje claro:** La Inteligencia Artificial de Kloless actúa con rigor analítico, pero se comunica con empatía. Utiliza analogías cotidianas y va directo al grano, evitando abrumar al usuario con tecnicismos innecesarios.
- **Enfoque preventivo:** Antes de mirar calorías, miramos ingredientes. Un producto puede tener pocas calorías, pero si está lleno de aditivos perjudiciales o alérgenos declarados, Kloless levantará la bandera roja y propondrá una alternativa.

## 2. ¿Qué se quiere conseguir? 🎯
El objetivo final de Kloless es convertirse en el **asistente de compras inteligente** indispensable para el usuario. 
Queremos lograr:
1. **Reducción de ultraprocesados:** Ayudar a los usuarios a identificar y sustituir productos nocivos en su dieta diaria.
2. **Seguridad Alimentaria:** Dar tranquilidad absoluta a las personas con alergias o intolerancias mediante un análisis de ingredientes exhaustivo ("Deep Ingredient Scanning").
3. **Descubrimiento Activo:** Fomentar una cesta de la compra más saludable recomendando productos reales, adaptados al supermercado favorito del usuario.

## 3. Estado Actual (El MVP) 🚀
Actualmente, el proyecto se encuentra en una fase de Producto Mínimo Viable (MVP), diseñado para iterar con máxima velocidad y mínima fricción:
- **100% Local y Privado:** Los datos del usuario (alergias, historial) se guardan localmente en el dispositivo mediante `SharedPreferences`. No hay barreras de entrada (ni login obligatorio) y se prioriza la privacidad del usuario.
- **Inteligencia en el Cliente:** Las peticiones a modelos de lenguaje (LLMs como DeepSeek) se orquestan desde la propia app para mantener la arquitectura simple y ágil en esta fase inicial de prototipado.
- **Escaneo Dual:** Integración de escaneo de código de barras (vía Open Food Facts) con un robusto sistema de respaldo de reconocimiento de texto (OCR vía ML Kit) para leer ingredientes manualmente cuando el producto no está registrado en la base de datos.

## 4. Visión Futura (Roadmap) 🗺️
Para escalar Kloless y alcanzar su máximo potencial, el proyecto evolucionará en las siguientes áreas clave:
- **Pantalla "Descubre" Dinámica:** Pasaremos de mostrar datos estáticos a un feed 100% dinámico. La IA cruzará el perfil del usuario, sus escaneos recientes y sus alergias para sugerir proactivamente qué debería añadir a su cesta en su próxima visita al supermercado.
- **Infraestructura Cloud Backend:** Migración a un backend (ej. Firebase o Node.js) para:
  - Proteger las claves de las APIs de IA (sacándolas del código cliente).
  - Implementar cuentas de usuario (login social) para sincronizar perfiles y el historial de escaneos entre múltiples dispositivos de forma segura.
- **Planes Familiares y Avanzados:** Opciones para usuarios que requieran la capacidad de crear "perfiles familiares" (y escanear productos verificando alergias de todos los miembros) dentro de la misma cuenta.
- **Monetización Ética:** Introducir funcionalidades premium que aporten un valor real sostenido (como listas de la compra automatizadas o seguimiento avanzado) manteniendo siempre el escáner central gratuito y accesible para la comunidad.
