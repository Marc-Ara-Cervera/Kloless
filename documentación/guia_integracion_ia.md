# 🧠 Guía de Integración de Inteligencia Artificial (DeepSeek)

Este documento detalla el funcionamiento interno de la integración de **DeepSeek** en el archivo `llm_ai_service.dart`. Aquí descubrirás cómo la IA razona de manera autónoma, qué datos recibe para personalizar sus respuestas y cómo utiliza herramientas externas para tomar decisiones.

---

## 1. Arquitectura y el Bucle de "Tool Calling"

La aplicación no se limita a hacerle una simple pregunta a la IA y esperar una respuesta de texto. Utiliza un patrón avanzado llamado **Tool Calling** (Llamada a Herramientas) o **Arquitectura de Agente**.

> [!NOTE]
> **Analogía del Chef y el Ayudante**
> Imagina que la IA (DeepSeek) es un Chef Maestro encerrado en una cocina (sin acceso a internet) y tu aplicación en Flutter es su Ayudante. 
> El Chef no puede ver qué hay en la despensa, así que te da instrucciones: *"Ayudante, búscame alternativas saludables de yogur en Mercadona"*. El ayudante (la App) va, busca los datos y se los trae al Chef. Con esa nueva información, el Chef evalúa y finalmente te entrega el plato terminado (la evaluación nutricional).

### ¿Cómo funciona el Bucle (Agent Loop)?

1. **Inicio:** Se le envían a la IA las instrucciones (`system prompt`), los datos del producto (`user prompt`) y un menú de herramientas (`tools`) que puede utilizar.
2. **Razonamiento:** La IA analiza la situación. Si necesita más información o necesita dar un resultado estructurado, en lugar de responder con texto normal, "pide usar una herramienta".
3. **Ejecución Local:** La aplicación en Flutter intercepta esa petición, ejecuta la función local correspondiente (ej. buscar en la base de datos) y le devuelve los resultados a la IA en un nuevo mensaje con el rol `"tool"`.
4. **Iteración:** La IA vuelve a pensar con la nueva información. Este bucle se repite hasta que la IA utiliza la herramienta de cierre (`registrar_evaluacion_nutricional`) o se alcanza un límite de seguridad (en este caso, 3 iteraciones para evitar bucles infinitos).

---

## 2. Inyección de Datos: El Contexto del Modelo

Para que DeepSeek actúe como un nutricionista hiper-personalizado, se le inyecta un contexto muy preciso en dos partes:

### 🎭 System Prompt (El Cerebro y las Reglas)
Define la "personalidad" de la IA y sus reglas inquebrantables.
- **Rol:** Nutricionista Deportivo Clínico experto y estricto.
- **Reglas Críticas:** Rechazo automático ante cualquier ingrediente que coincida con las alergias del usuario.
- **Formato:** Instrucciones sobre cómo debe responder (usar analogías, ser muy breve, usar español castellano).

### 👤 User Prompt (El Paciente y el Producto)
Contiene la información exacta del usuario y el alimento escaneado.
- **Objetivos:** Ej. *"Perder Grasa (déficit calórico)"* o *"Ganar Masa Muscular"*.
- **Alergias:** Se inyectan directamente desde el perfil del usuario.
- **Supermercado Favorito:** Para contextualizar futuras búsquedas.
- **Producto:** Nombre, Ingredientes exactos y una tabla nutricional desglosada (Calorías, Proteínas, Grasas, Azúcares, Sal).

> [!IMPORTANT]
> Esta inyección dinámica es la que permite que un mismo producto de avena sea "Aprobado" para alguien buscando ganar masa muscular, pero "Rechazado" (con advertencia de alerta máxima) si el usuario es celíaco.

---

## 3. Las Herramientas (Tools) Actuales

Actualmente, el Chef (DeepSeek) tiene acceso a dos herramientas fundamentales definidas en la lista `tools`:

### 🔍 `buscar_alternativas_supermercado`
- **Cuándo se usa:** Si la IA detecta que el producto es malo (por macros o alergias), llama a esta herramienta antes de dar el veredicto.
- **Qué recibe:** La `categoria` del alimento y el `supermercado` favorito del usuario.
- **Qué hace la App:** Llama a `OpenFoodFactsService.buscarAlternativas` y le devuelve una lista de productos más saludables.
- **Resultado:** Permite que la IA no solo diga "Esto es malo", sino "Esto es malo, pero te recomiendo comprar la marca X que sí está en tu supermercado".

### 📝 `registrar_evaluacion_nutricional`
- **Cuándo se usa:** Es la **herramienta final**. Se usa siempre para entregar el resultado estructurado a la aplicación.
- **Qué recibe:** Un estado (`is_approved`), un mensaje explicativo, y listas de nutrientes e ingredientes malos (`bad_nutrients`, `bad_ingredients`).
- **Qué hace la App:** Transforma este JSON en un objeto `ScanResult`, rompe el bucle (`done = true`) y muestra la pantalla de resultados al usuario.

---

## 4. Tutorial: Cómo Crear e Integrar una Nueva Herramienta

Si en el futuro deseas que la IA pueda, por ejemplo, "buscar recetas con un producto", sigue estos 4 sencillos pasos.

### Paso 1: Definir la herramienta en el array JSON
Dentro de `llm_ai_service.dart`, busca la lista `final tools = [...]` y añade la firma de tu nueva función siguiendo el estándar JSON Schema de OpenAI/DeepSeek:

```dart
{
  "type": "function",
  "function": {
    "name": "buscar_receta_con_ingrediente",
    "description": "Busca una receta saludable usando el producto escaneado como base.",
    "parameters": {
      "type": "object",
      "properties": {
        "ingrediente_principal": {
          "type": "string",
          "description": "El nombre genérico del ingrediente."
        }
      },
      "required": ["ingrediente_principal"]
    }
  }
}
```

### Paso 2: Instruir a la IA en el System Prompt
Añade una línea en el `systemPrompt` para explicarle al modelo *cuándo* usar la nueva herramienta.

```diff
  DIRECTRICES PARA EL MENSAJE:
  - Si el producto es rechazado... usa `buscar_alternativas_supermercado`.
+ - Si el producto es muy bueno y rico en proteínas, usa `buscar_receta_con_ingrediente` para sugerir una comida.
```

### Paso 3: Capturar la llamada en el bucle
En la zona del bucle `while`, dentro del `for (var toolCall in toolCalls)`, añade una nueva validación `else if` para capturar cuando la IA pida usar tu herramienta:

```dart
} else if (functionName == 'buscar_receta_con_ingrediente') {
  // 1. Extraer los parámetros que nos envió la IA
  final ingrediente = arguments['ingrediente_principal'] ?? '';
  
  // 2. Ejecutar nuestra lógica de Flutter (Ej. llamar a una API de recetas)
  final receta = await MiServicioDeRecetas.buscar(ingrediente);
  
  // 3. Devolverle el resultado a la IA en el historial de mensajes
  messages.add({
    "role": "tool",
    "tool_call_id": toolCall['id'],
    "content": receta.toString()
  });
}
```

> [!TIP]
> **El ID de la herramienta es vital.** Fíjate que al devolver los datos a la IA, siempre enviamos `tool_call_id: toolCall['id']`. Es la forma que tiene la IA de saber a qué petición concreta (qué receta pidió) le estás respondiendo.

### Paso 4: Dejar que la IA retome el control
Una vez que has añadido el resultado a la lista `messages`, **no debes hacer nada más ni cambiar la variable `done`**. 

Al terminar esta iteración del bucle, el código volverá a llamar a DeepSeek (pasándole todo el historial de mensajes, incluida tu nueva receta). La IA leerá esos datos frescos, los procesará, y decidirá si necesita usar otra herramienta o si ya puede emitir el veredicto final llamando a `registrar_evaluacion_nutricional`.
