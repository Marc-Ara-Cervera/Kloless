# Reporte de Análisis Técnico de la Arquitectura de Caloget

Este reporte contiene un análisis detallado y riguroso de la estructura del código de la aplicación Caloget (Kloless). Se enfoca en la integración del cliente API de Open Food Facts, el proveedor del perfil del usuario y el cálculo del BMR, la configuración y llamadas a DeepSeek (IA), el flujo de pantallas y procesamiento del escaneo, y el entorno de pruebas.

---

## 1. Cliente de la API de Open Food Facts

La integración con **Open Food Facts (OFF)** se encuentra implementada en el archivo `lib/services/open_food_facts_service.dart`. Este servicio no utiliza ninguna biblioteca SDK de terceros; realiza peticiones HTTP directas a los servidores públicos de Open Food Facts utilizando el paquete `http` de Dart.

### Configuración de Cabeceras
Todas las solicitudes envían obligatoriamente la cabecera `User-Agent: CalogetApp/1.0`. Esto es un requisito de la API de OFF para identificar y evitar el bloqueo del tráfico de la aplicación.

### Métodos y Endpoints Ofrecidos

1. **`buscarProductoPorEAN(String ean)`**
   * **Endpoint:** `https://world.openfoodfacts.org/api/v0/product/$ean.json`
   * **Propósito:** Busca un alimento por su código de barras (EAN/UPC) en la base de datos de OFF.
   * **Retorno:** Si encuentra el producto, decodifica los datos nutricionales por 100 gramos (calorías, proteínas, carbohidratos, grasas, grasas saturadas, azúcares, fibra, sal, polialcoholes), el nombre del producto en español (`product_name_es` o `product_name`) y los ingredientes, mapeándolos en una clase estructurada `NutritionalData`. Si no existe, retorna `null`.

2. **`buscarAlternativas(String categoria, String supermercado)`**
   * **Endpoint:** `https://world.openfoodfacts.org/cgi/search.pl?action=process&tagtype_0=categories&tag_contains_0=contains&tag_0=$categoria&sort_by=nutriscore_score&page_size=3&json=true`
   * **Propósito:** Busca alternativas de alimentos más saludables (ordenadas por el mejor Nutri-Score) para una categoría específica y opcionalmente filtrando por un supermercado.
   * **Retorno:** Un texto legible (`Future<String>`) que enumera las 3 mejores alternativas con sus marcas y calificaciones de Nutri-Score.

3. **`buscarAlternativasConEAN(String categoria, String supermercado)`**
   * **Endpoint:** Similar al de `buscarAlternativas`, pero configurado para retornar datos estructurados para hasta 4 productos.
   * **Retorno:** Un listado estructurado (`Future<List<Map<String, dynamic>>>`) que contiene el código (EAN), nombre del producto, marca y Nutri-Score de cada alternativa encontrada.

4. **`obtenerTarjetaAlimento(String ean, GoalType goal)`**
   * **Endpoint:** `https://world.openfoodfacts.org/api/v0/product/$ean.json`
   * **Propósito:** Obtiene los datos esenciales y la imagen frontal del producto (`image_front_url` o `image_url`) y calcula dinámicamente un texto destacado (`highlightText`) en base al objetivo nutricional activo del usuario (`GoalType`).
   * **Retorno:** Un objeto `FoodCardData` listo para mostrarse en la UI como tarjeta de sugerencia.

---

> ### 💡 Analogía: El Catálogo de la Biblioteca Pública
> Imagina que **Open Food Facts** es una inmensa biblioteca pública de alimentos a nivel mundial. Cada producto de alimentación es un libro, y su código de barras (EAN) es su código ISBN. 
> * Cuando usas `buscarProductoPorEAN`, es como ir al mostrador de la biblioteca con el ISBN y pedir la ficha del libro para ver su tabla de contenido nutricional.
> * Si el libro no está registrado, no pasa nada: la aplicación te pide que hagas una foto de la contraportada (información nutricional del producto) para que Kloless la lea manualmente mediante su servicio OCR y tú puedas registrar la ficha por ti mismo.

---

## 2. Perfil de Usuario y Gestión de Metas

La lógica que maneja los datos personales, los objetivos del usuario y sus preferencias de IA se encuentra centralizada en `lib/providers/user_profile_provider.dart` en la clase `UserProfileProvider`. Utiliza la arquitectura de gestión de estado `ChangeNotifier` de Flutter y persiste los datos de forma local en el dispositivo a través de `SharedPreferences`.

### Datos Biométricos y Variables del Perfil
El proveedor almacena las siguientes propiedades reactivas:
* **Edad (`_age`):** Entero, por defecto `30`.
* **Peso (`_weight`):** Doble, por defecto `70.0 kg`.
* **Altura (`_height`):** Doble, por defecto `170.0 cm`.
* **Género (`_gender`):** Cadena de texto, por defecto `"Masculino"`.
* **Alergias e Intolerancias (`_allergies`):** Lista de cadenas de texto (`List<String>`).
* **Supermercado preferido (`_preferredSupermarket`):** Por defecto `"Ninguno"`.

### Tipos de Metas (`GoalType`)
Caloget ofrece **7 objetivos de metas nutricionales** que guiarán la evaluación del nutricionista IA:
1. `gainMuscle` (Ganar Músculo)
2. `loseFat` (Perder Grasa)
3. `maintainBalance` (Mantenimiento y Equilibrio)
4. `volume` (Volumen / Bulking)
5. `definition` (Definición / Cutting)
6. `sportsPerformance` (Rendimiento Deportivo)
7. `generalHealth` (Salud General)

### Cálculo de la Tasa Metabólica Basal (BMR)
El BMR representa el consumo mínimo de energía del cuerpo. La aplicación calcula el BMR utilizando la fórmula de **Mifflin-St Jeor** diferenciada por sexo:
* **Para Hombres (`'Masculino'` o `'Hombre'`):**
  $$\text{BMR} = (10 \times \text{peso en kg}) + (6.25 \times \text{altura en cm}) - (5 \times \text{edad en años}) + 5$$
* **Para Mujeres (cualquier otro valor):**
  $$\text{BMR} = (10 \times \text{peso en kg}) + (6.25 \times \text{altura en cm}) - (5 \times \text{edad en años}) - 161$$

### Configuración del Asistente Nutricional IA
El usuario también puede configurar la personalidad del nutricionista de inteligencia artificial:
* **Longitud de respuesta (`ResponseLength`):** `concise` (10-15 palabras), `balanced` (20-30 palabras), o `detailed` (35-50 palabras).
* **Tono de comunicación (`CommunicationTone`):** `formal` (profesional y clínico) o `informal` (cercano y amigable).
* **Estilo de entrega (`CommunicationStyle`):** `warm` (empático, incluye analogías cotidianas y motivación) o `direct` (sin rodeos, directo a los datos concretos).

---

> ### 💡 Analogía: El Consumo en Espera (Standby) de una Casa Inteligente
> El **BMR (Tasa Metabólica Basal)** es exactamente como el consumo eléctrico en espera (*standby*) de una casa inteligente cuando no hay nadie adentro. 
> Aunque no estés cocinando ni usando la televisión, la casa sigue consumiendo energía para mantener encendido el frigorífico, el router de internet y las cámaras de seguridad. En nuestro cuerpo, el BMR es la cantidad de energía en calorías que tu organismo gasta simplemente por mantener encendido tu corazón, tus pulmones y tus células, incluso si estuvieras durmiendo en el sofá las 24 horas del día.

---

## 3. Configuración y Llamadas a DeepSeek

La comunicación con el modelo de lenguaje de Inteligencia Artificial está en `lib/services/llm_ai_service.dart`.

### Detalles de la API
* **Endpoint:** `https://api.deepseek.com/chat/completions`
* **Modelo:** `"deepseek-chat"` (que corresponde a DeepSeek-V3)
* **API Key:** Está declarada de manera directa (hardcoded) en el código como:
  ```dart
  const deepSeekApiKey = 'sk-f19212e113e64811b0897a42a823597b';
  ```
  *(Nota: Se incluye una verificación que comprueba si la API Key está vacía o si se está ejecutando un test para activar un evaluador de reglas local de respaldo).*

### Implementación y Flujo de Llamadas (Tool Calling)
El servicio implementa una lógica interactiva de **múltiples turnos con llamada a funciones (Tool Calling)** dentro de un bucle `while` (con un máximo de 5 intentos):
1. **Generación del Prompt del Sistema:** Se genera de forma dinámica agregando las instrucciones de la personalidad elegida por el usuario (longitud del texto en palabras, tono formal o informal, y estilo directo o empático con analogías).
2. **Generación del Prompt de Usuario:** Inyecta las métricas biológicas del usuario (edad, peso, altura, BMR calculado), alergias activas, supermercado preferido y los datos nutricionales y de ingredientes del producto escaneado.
3. **Definición de Herramientas (Tools):** Se le proporcionan tres herramientas al modelo de IA en formato JSON Schema:
   * `registrar_evaluacion_nutricional`: Permite al modelo enviar su decisión estructurada: razonamiento paso a paso, si está aprobado (`is_approved`), el mensaje personalizado para el usuario, los nutrientes excedidos (`bad_nutrients`), ingredientes no recomendables (`bad_ingredients`) y la categoría estimada (`estimated_category`).
   * `buscar_alternativas_supermercado`: Permite a la IA buscar alternativas saludables dentro de la base de datos de Open Food Facts para una categoría.
   * `crear_tarjeta_alimento`: Permite a la IA solicitar la ficha con imagen de un producto por su código EAN.
4. **Bucle de Ejecución:**
   * La IA procesa los datos y decide si necesita llamar a herramientas de búsqueda de alternativas saludables (si el producto escaneado se descarta o requiere cuidado).
   * La aplicación ejecuta de forma asíncrona los métodos locales de `OpenFoodFactsService` y devuelve las respuestas JSON a la IA en el siguiente turno.
   * Cuando la IA está lista, ejecuta `registrar_evaluacion_nutricional` aportando el veredicto estructurado definitivo, lo que rompe el bucle de ejecución y devuelve el resultado a las pantallas.

---

> ### 💡 Analogía: La Consulta de un Médico Especialista
> La llamada a funciones de la IA (*Tool Calling*) es como una consulta con un médico. 
> Si entras a la consulta y el médico te ve cansado, no te receta un medicamento al azar inmediatamente. Primero, te pide que vayas a realizarte unas acciones específicas (las herramientas): te manda a hacer un análisis de sangre (`buscar_alternativas_supermercado`) y una radiografía (`crear_tarjeta_alimento`). Cuando vuelves al consultorio con los resultados impresos de esas pruebas, el médico los revisa en su mesa y, basándose en la evidencia médica real de los resultados, te firma la receta estructurada definitiva (`registrar_evaluacion_nutricional`).

---

## 4. Pantallas de Escaneo y Resultados

El flujo visual de escaneo y visualización se compone de una secuencia de pantallas conectadas en base a si el código de barras está registrado o si requiere captura de fotografía.

### El Flujo de Escaneo Paso a Paso

```
    [Pantalla de Cámara] (ScanScreen)
             │
      ¿Se detecta EAN?
       ├── SÍ ──> Buscar en Open Food Facts (OFF)
       │                 │
       │           ¿Tiene ingredientes en OFF?
       │            ├── SÍ ──> [Agua Cargando] (Lottie) ──> LLM IA ──> [Aprobado o Alerta]
       │            └── NO ──> [Revisar Datos] (ScanReviewScreen)
       │                              │
       │                        (Siguiente) ──> [Foto Ingredientes] ──> [Revisar Ingredientes] ──> LLM IA ──> [Resultado]
       │
       └── NO ──> Cambiar a Modo Foto ──> Capturar Foto Nutrientes ──> [Revisar Datos]
```

### Detalle de Pantallas

1. **`ScanScreen` (Pantalla de Cámara Principal):**
   * Inicializa la cámara trasera utilizando el flujo continuo de imágenes cada 800 ms.
   * Utiliza el lector de códigos de barras local de **Google ML Kit Barcode Scanning**.
   * Si detecta un código EAN válido:
     * Si el producto se encuentra en OFF con ingredientes declarados: Muestra una transición suave y hermosa de llenado de agua (`WaterLoadingScreen` con animación Lottie), ejecuta la llamada a la IA de DeepSeek, y realiza una animación de desvanecimiento hacia las pantallas de resultados.
     * Si no tiene ingredientes o no se encuentra en OFF: Pasa al flujo manual.
   * Si no se detecta código de barras, el usuario puede alternar al modo de foto manual. El botón de obturador toma una foto de la tabla de nutrición y utiliza el reconocedor de texto de **Google ML Kit Text Recognition** para extraer los datos de la imagen.

2. **`ScanReviewScreen` (Revisión de Nutrientes):**
   * Formulario visual donde el usuario revisa los números leídos por el lector OCR (calorías, grasas, proteínas, etc.). Permite corregir fallos típicos del lector (por ejemplo, omitir una coma decimal).
   * Al pulsar "Siguiente", navega a la toma de fotos de los ingredientes (`ScanIngredientsScreen`) y luego a su revisión de texto (`ScanIngredientsReviewScreen`).
   * Permite omitir la lectura de ingredientes y llamar directamente al análisis de la IA con macros limpios.

3. **Procesamiento OCR Avanzado (`AIScannerService`):**
   * El servicio cuenta con un algoritmo para alinear las cajas de texto leídas por ML Kit por sus coordenadas verticales Y, agrupando filas de forma correcta y ordenándolas de izquierda a derecha. Esto soluciona el problema de que el lector lea por columnas en lugar de filas.
   * Limpia anomalías típicas (como corregir la letra `o` leída como `0`, o la letra `g` leída como el número `9` al final de los gramos de proteínas o grasas).

4. **Pantallas de Resultados:**
   * **`ScanResultApprovedScreen` (Aprobado - Verde):** Muestra un gran distintivo en 3D con estilo gamificado (similar a los logros de Duolingo) indicando que el producto es apto, junto con el consejo personalizado de la IA y tarjetas de productos recomendados.
   * **`ScanResultWarningScreen` (Alerta - Naranja):** Si el producto no es apto (debido a alérgenos, exceso de azúcares, ingredientes refinados o grasas saturadas), muestra el distintivo 3D de advertencia en color naranja, pastillas individuales con los nutrientes/ingredientes infractores detectados de forma clara, y tarjetas deslizables con alternativas recomendadas obtenidas de la API de OFF.

---

> ### 💡 Analogía: El Fotógrafo de Clase
> El alineamiento de texto OCR por coordenadas de altura Y funciona exactamente como un fotógrafo organizando a un grupo de niños revoltosos para la foto escolar de fin de año. 
> Si los niños estuvieran dispersos sin orden por todo el patio, sería imposible pasar la lista en orden. El fotógrafo primero los coloca en filas escalonadas de diferente altura en las gradas (agrupar líneas por coordenada Y). Una vez que todos están estables en sus escalones correspondientes, los ordena de izquierda a derecha por número de lista para tomar la foto en perfecto orden (ordenar palabras por coordenada X dentro de cada fila agrupada). Esto evita que los datos de calorías se mezclen con los gramos de grasa de otra fila de la tabla nutricional.

---

## 5. Entorno de Pruebas y Comandos

El proyecto contiene una suite de pruebas automatizadas que verifican el correcto funcionamiento de las características principales de Caloget.

### Ubicación del Archivo de Pruebas
* **Ruta Real:** El archivo de pruebas principal está ubicado en **`test/app_test.dart`**.
* **Discrepancia en la Documentación:** En los archivos de diseño del proyecto (`TEST_READY.md` y `TEST_INFRA.md`), se describe erróneamente el comando del ejecutor de pruebas haciendo referencia a una carpeta inexistente: `flutter test integration_test/app_test.dart`. La carpeta `integration_test` no existe en la estructura física del proyecto.

### Comando para Correr las Pruebas
Para ejecutar las pruebas del proyecto de manera exitosa, el comando correcto que se debe ejecutar en la raíz del proyecto es:
```powershell
flutter test test/app_test.dart
```

### Características Cubiertas en las Pruebas
Las pruebas simulan el flujo completo de la aplicación (E2E) mediante mockeos herméticos de los canales del sistema (ML Kit de Barcode y Text Recognition, Path Provider y respuestas HTTP simuladas del servidor DeepSeek). Se validan 12 casos de prueba divididos en:

1. **Entrada de Datos Biométricos (F1):** Introduce valores de edad, peso y altura en los selectores interactivos de la interfaz y comprueba que se actualicen y persistan en el almacenamiento `SharedPreferences`.
2. **Cálculo de BMR (F2):** Verifica que la ecuación de Mifflin-St Jeor calcule de forma matemática y precisa el metabolismo basal del usuario en pantalla en base a sus cambios biológicos.
3. **Selección de Metas (F3):** Prueba la interactividad de la selección de metas en la UI y la actualización del índice correspondiente.
4. **Valores Límite (Boundary Values):** Verifica que la aplicación acepte valores límite válidos (ej. Peso: 30kg a 150kg; Edad: 12 a 100 años) y rechace o limite adecuadamente valores inválidos o de arrastre fuera de rango para evitar corrupciones de datos.
5. **Transición de Estados (F4 - Tiers 3):** Simula la navegación entre pestañas (de 'Tu Zona' a 'Descubre' y regreso) validando que los datos introducidos no se pierdan al destruir el estado temporal de la pantalla.
6. **Escenarios Integrados (Tier 4):**
   * **Escenario 1:** Simulación de primer inicio con selección de meta 'Bajar de Grasa' y verificación de datos persistidos.
   * **Escenario 2:** Comprobación de que la UI cargue correctamente valores preexistentes al inicializar la aplicación con datos guardados.
   * **Escenario 3 (Inyección de Contexto de IA):** Comprueba que, al activar una consulta con el servicio AI, las cabeceras y payloads HTTP dirigidos a DeepSeek incluyan de forma exacta la edad, peso y meta activa del usuario para garantizar la personalización del nutricionista IA.
   * **Escenario 4:** Edición de metas con datos precargados y persistencia.
   * **Escenario 5:** Verificación de robustez ante entradas de datos parciales o vacías sin provocar caídas (*crashes*) de la aplicación.

### Resultado de la Ejecución
Las pruebas se han ejecutado y verificado en el entorno local, con un resultado satisfactorio:
```text
All tests passed! (12 tests exitosos)
```
