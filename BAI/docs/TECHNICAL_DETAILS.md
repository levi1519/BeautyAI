# BeautyAI - Detalles Técnicos

Este documento proporciona información técnica detallada sobre la implementación de BeautyAI para desarrolladores y reclutadores técnicos.

## Índice

1. [Arquitectura de Modelos ML](#arquitectura-de-modelos-ml)
2. [Pipeline de Procesamiento](#pipeline-de-procesamiento)
3. [Optimizaciones de Rendimiento](#optimizaciones-de-rendimiento)
4. [Decisiones de Diseño](#decisiones-de-diseño)
5. [Escalabilidad](#escalabilidad)

---

## Arquitectura de Modelos ML

### 1. Modelo de Tono de Piel (skintone_model.keras)

**Tipo:** Red Neuronal Densa (Fully Connected)

**Arquitectura:**
```python
Input: (480, 480, 3) RGB Image
    ↓
Flatten: (691,200)
    ↓
Dense(50, activation='relu')
    ↓
Dense(50, activation='relu')
    ↓
Dense(2, activation='softmax')
    ↓
Output: [dark_probability, light_probability]
```

**Especificaciones:**
- **Parámetros totales:** ~34.5M
- **Epochs de entrenamiento:** 50 con Early Stopping
- **Función de pérdida:** Categorical Crossentropy
- **Optimizador:** Adam
- **Métricas:** Accuracy
- **Normalización:** Imágenes divididas por 255 (rango 0-1)

**Clases:**
- `0` → Piel morena/oscura
- `1` → Piel clara

**Preprocesamiento:**
```python
# Detección de rostro
face_cascade = cv2.CascadeClassifier('haarcascade_frontalface_default.xml')
faces = face_cascade.detectMultiScale(gray, 1.1, 4)

# Crop y resize
face_crop = img[y:y+h, x:x+w]
face_resized = cv2.resize(face_crop, (480, 480))

# Normalización
face_normalized = face_resized / 255.0
```

---

### 2. Modelo de Forma Facial (faceshape_model.keras)

**Tipo:** Red Neuronal Convolucional (CNN)

**Arquitectura:**
```python
Input: (480, 480, 3) RGB Image
    ↓
Conv2D(32, (3,3), activation='relu') → MaxPooling2D(2,2)
    ↓
Conv2D(64, (3,3), activation='relu') → MaxPooling2D(2,2)
    ↓
Conv2D(128, (3,3), activation='relu') → MaxPooling2D(2,2)
    ↓
Flatten
    ↓
Dense(128, activation='relu')
    ↓
Dropout(0.5)
    ↓
Dense(5, activation='softmax')
    ↓
Output: [heart, oblong, oval, round, square]
```

**Especificaciones:**
- **Parámetros totales:** ~52M
- **Epochs de entrenamiento:** 30
- **Función de pérdida:** Categorical Crossentropy
- **Optimizador:** Adam
- **Data Augmentation:** Rotación, flip horizontal, zoom
- **Dropout:** 0.5 para prevenir overfitting

**Clases:**
- `0` → Heart (Corazón)
- `1` → Oblong (Alargado)
- `2` → Oval (Ovalado)
- `3` → Round (Redondo)
- `4` → Square (Cuadrado)

**Características Extraídas:**
- Mapas de características de bordes (primeras capas)
- Texturas faciales (capas intermedias)
- Patrones geométricos de alto nivel (últimas capas)

---

### 3. Modelo de Landmarks Faciales (lbfmodel.yaml)

**Tipo:** Local Binary Features (LBF) - OpenCV

**Función:** Detectar 68 puntos de referencia en el rostro

**Puntos clave:**
```
0-16:   Contorno de la mandíbula
17-21:  Ceja izquierda
22-26:  Ceja derecha
27-35:  Nariz
36-41:  Ojo izquierdo
42-47:  Ojo derecho
48-67:  Boca y labios
```

**Uso en BeautyAI:**
- Análisis de proporciones faciales
- Detección de región de interés (ROI) para análisis de subtono
- Visualización para usuarios (overlay de puntos)
- Cálculo de simetría facial

**Implementación:**
```python
facemark = cv2.face.createFacemarkLBF()
facemark.loadModel('lbfmodel.yaml')
success, landmarks = facemark.fit(gray, faces)

# Extraer región de mejilla derecha para análisis de subtono
cheek_region = landmarks[0][0][30:35]  # Puntos específicos
```

---

### 4. Modelo de Segmentación de Cabello (hair_segmenter.tflite)

**Tipo:** MediaPipe Segmentation (TensorFlow Lite)

**Función:** Crear máscara binaria de cabello vs fondo

**Ventajas de TFLite:**
- **Tamaño reducido:** 764KB vs 50MB+ de modelos completos
- **Inferencia rápida:** Optimizado para CPU
- **Baja latencia:** ~200ms en CPU promedio

**Pipeline de coloración:**
```python
# 1. Segmentación
mask = mp.solutions.selfie_segmentation.process(image)

# 2. Conversión a LAB
lab = cv2.cvtColor(image, cv2.COLOR_BGR2LAB)
l, a, b = cv2.split(lab)

# 3. Aplicar color preservando luminosidad
target_lab = hex_to_lab(hex_color)
a_new = np.where(mask, target_lab[1], a)
b_new = np.where(mask, target_lab[2], b)

# 4. Reconstruir imagen
result = cv2.merge([l, a_new, b_new])
result_bgr = cv2.cvtColor(result, cv2.COLOR_LAB2BGR)
```

---

## Pipeline de Procesamiento

### Flujo Completo: Recomendación de Cejas

```
1. Upload de imagen (Frontend)
        ↓
2. Validación de formato (Django)
        ↓
3. Guardado en media/user_{id}/uploaded_image.jpg
        ↓
4. Detección facial (OpenCV Haar Cascades)
        ↓
5. Crop de rostro → face_rect.jpg
        ↓
6. Resize a 480x480 → face_crop.jpg
        ↓
7. Predicción CNN → [0.05, 0.10, 0.75, 0.08, 0.02]
        ↓                    ↑ Máxima probabilidad: Oval
8. Detección de landmarks (LBF)
        ↓
9. Overlay de landmarks → face_landmarks.jpg
        ↓
10. Mapeo a recomendaciones (constants.py)
        ↓
11. Respuesta JSON con URLs de imágenes
        ↓
12. Renderizado en modal (Frontend)
```

**Tiempo total:** ~2-3 segundos

---

### Flujo Completo: Tono de Cabello con Try-On

```
1. Análisis de tono de piel (ver sección anterior)
        ↓
2. Detección de landmarks → ROI de mejilla
        ↓
3. Conversión a HSV → mean_hue = 7.23
        ↓
4. Clasificación de subtono:
   - Si hue < 5.21 → Cálido
   - Si hue < 10.34 → Neutral
   - Si hue >= 10.34 → Frío
        ↓
5. Query a base de datos (constants.py)
        ↓
6. Retorno de 10-15 recomendaciones con:
   - Nombres comerciales
   - Códigos ICC
   - Hexadecimales
   - Marcas
        ↓
7. [OPCIONAL] Usuario selecciona color para try-on
        ↓
8. Segmentación de cabello (MediaPipe)
        ↓
9. Aplicación de color en espacio LAB
        ↓
10. Guardado de resultado → recolor_hair.jpg
```

---

## Optimizaciones de Rendimiento

### 1. Carga Única de Modelos

**Problema:** Cargar modelos en cada request consume 5-10 segundos.

**Solución:**
```python
# En módulo-level (se ejecuta una sola vez)
SKIN_TONE_MODEL = load_model('models/skintone_model.keras')
FACE_SHAPE_MODEL = load_model('models/faceshape_model.keras')
FACEMARK = cv2.face.createFacemarkLBF()
FACEMARK.loadModel('models/lbfmodel.yaml')

# Las funciones solo usan los modelos pre-cargados
def predict_skin_tone(image):
    prediction = SKIN_TONE_MODEL.predict(image)  # Rápido
```

**Resultado:** Primera request ~3s, siguientes ~2s

---

### 2. Uso de NumPy Vectorizado

**Antes:**
```python
for i in range(height):
    for j in range(width):
        if mask[i][j]:
            image[i][j] = new_color
```

**Después:**
```python
image = np.where(mask[:,:,None], new_color, image)
```

**Mejora:** 50x más rápido (de ~5s a ~0.1s)

---

### 3. Resolución Optimizada

**Decisión:** Usar 480x480 en lugar de resoluciones mayores

**Razones:**
- Balance entre precisión y velocidad
- Suficiente para detectar características faciales
- Reduce carga computacional en inferencia
- Modelos entrenados en esta resolución

**Impacto:**
- 1920x1080 → 2,073,600 píxeles → ~8s de inferencia
- 480x480 → 230,400 píxeles → ~2s de inferencia
- **Mejora:** 4x más rápido con <5% pérdida de precisión

---

### 4. Lazy Loading de MediaPipe

```python
# Solo cargar cuando se necesita try-on
if try_on_requested:
    from beautyai.hairSegmentation import apply_hair_color
    result = apply_hair_color(image, hex_color)
```

---

## Decisiones de Diseño

### 1. Por qué SQLite en lugar de PostgreSQL

**Justificación:**
- Proyecto educativo/demostración
- <1000 usuarios esperados
- Sin necesidad de concurrencia masiva
- Facilidad de setup para demos
- Portabilidad (archivo único)

**Para producción:** Migrar a PostgreSQL con mínimos cambios

---

### 2. Por qué Espacio LAB para Coloración

**Alternativas consideradas:**
- **RGB:** No preserva luminosidad, resultados artificiales
- **HSV:** Difícil manipular saturación sin artefactos
- **LAB:** Separa luminosidad (L) de color (A, B)

**Ventaja de LAB:**
```python
# Preserva volumen y textura del cabello original
l_channel_original  # No se modifica
a_channel = new_color_a  # Solo se cambia el tono
b_channel = new_color_b
```

---

### 3. Por qué Landmarks en lugar de Solo CNN

**Razón:** Las CNNs dan clasificación, pero no localización exacta

**Uso de landmarks:**
- Validar predicción CNN (verificar proporciones)
- Extraer ROI específica para subtono
- Visualización para el usuario
- Futuras features (simetría, edad)

---

### 4. Estructura de Carpetas por Usuario

**Decisión:** `media/user_{id}/` en lugar de carpeta compartida

**Ventajas:**
- Previene colisiones de nombres
- Facilita limpieza de datos de usuario específico
- Mejora privacidad
- Organización clara para backups

---

## Escalabilidad

### Limitaciones Actuales

1. **Procesamiento síncrono:** Cada request bloquea hasta completar
2. **Almacenamiento local:** Archivos en disco del servidor
3. **Modelos en memoria:** ~1.5GB de RAM por worker
4. **Sin cache:** Misma imagen re-procesada si se sube dos veces

### Estrategia de Escalamiento

#### Fase 1: Optimización (0-1000 usuarios)
- Implementar cache de Redis para imágenes recientes
- Compresión de imágenes antes de procesamiento
- Rate limiting por usuario

#### Fase 2: Procesamiento Asíncrono (1000-10000 usuarios)
```python
# Usar Celery + Redis
from celery import shared_task

@shared_task
def process_face_async(image_path, user_id):
    result = predict_face_shape(image_path)
    # Notificar al usuario via WebSocket
    return result
```

#### Fase 3: Infraestructura Cloud (10000+ usuarios)
- **Almacenamiento:** AWS S3 / Google Cloud Storage
- **Modelos:** TensorFlow Serving en contenedores separados
- **Base de datos:** PostgreSQL con read replicas
- **CDN:** CloudFlare para imágenes estáticas
- **Load Balancer:** Nginx + múltiples workers Gunicorn

**Arquitectura propuesta:**
```
           ┌─────────────┐
           │   Nginx LB  │
           └──────┬──────┘
                  │
      ┌───────────┼───────────┐
      │           │           │
  ┌───▼───┐   ┌──▼────┐   ┌──▼────┐
  │Django │   │Django │   │Django │
  │Worker1│   │Worker2│   │Worker3│
  └───┬───┘   └───┬───┘   └───┬───┘
      │           │           │
      └───────────┼───────────┘
                  │
          ┌───────▼────────┐
          │  Redis Queue   │
          └───────┬────────┘
                  │
      ┌───────────┼───────────┐
      │           │           │
  ┌───▼────┐  ┌──▼─────┐ ┌───▼────┐
  │ Celery │  │ Celery │ │ Celery │
  │Worker1 │  │Worker2 │ │Worker3 │
  │+ GPU   │  │+ GPU   │ │+ GPU   │
  └────────┘  └────────┘ └────────┘
```

---

## Código Notable

### Detección Robusta de Rostros

```python
def detect_face_with_fallback(image_path):
    """Intenta múltiples métodos si el primero falla"""
    img = cv2.imread(image_path)
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    # Método 1: Haar Cascades estándar
    face_cascade = cv2.CascadeClassifier(
        cv2.data.haarcascades + 'haarcascade_frontalface_default.xml'
    )
    faces = face_cascade.detectMultiScale(gray, 1.1, 4)

    if len(faces) == 0:
        # Método 2: Haar Cascades alternativo
        face_cascade_alt = cv2.CascadeClassifier(
            cv2.data.haarcascades + 'haarcascade_frontalface_alt2.xml'
        )
        faces = face_cascade_alt.detectMultiScale(gray, 1.05, 6)

    if len(faces) == 0:
        raise RecognitionError("No se detectó ningún rostro en la imagen")

    # Retornar el rostro más grande
    return max(faces, key=lambda rect: rect[2] * rect[3])
```

### Cálculo Eficiente de Subtono

```python
def detect_skin_subtone(image, landmarks, skin_tone):
    """Analiza subtono en región específica de mejilla"""
    # Definir ROI (Región de Interés) en mejilla derecha
    cheek_points = landmarks[0][0][30:35]  # Puntos específicos del modelo

    # Crear máscara
    mask = np.zeros(image.shape[:2], dtype=np.uint8)
    cv2.fillConvexPoly(mask, cheek_points.astype(int), 255)

    # Extraer solo la región de interés
    roi = cv2.bitwise_and(image, image, mask=mask)

    # Convertir a HSV
    hsv = cv2.cvtColor(roi, cv2.COLOR_BGR2HSV)

    # Calcular hue promedio (excluyendo píxeles negros)
    hue_values = hsv[:,:,0][mask > 0]
    mean_hue = np.mean(hue_values)

    # Clasificar con umbrales calibrados
    thresholds = {
        'dark': {'warm': 4.96, 'neutral': 9.92},
        'light': {'warm': 5.21, 'neutral': 10.34}
    }

    t = thresholds[skin_tone]
    if mean_hue < t['warm']:
        return 'cálido'
    elif mean_hue < t['neutral']:
        return 'neutral'
    else:
        return 'frío'
```

---

## Testing y Validación

### Scripts de Testing

1. **beautyTest.py:** Valida modelo de tono de piel
2. **faceshapeTest.py:** Valida modelo de forma facial
3. **detectFaceTest.py:** Prueba detección en distintas condiciones

### Métricas de Evaluación

**Modelo de Tono de Piel:**
- Accuracy: ~92% en dataset de test
- Precision: 0.91 (clase dark), 0.93 (clase light)
- Recall: 0.89 (clase dark), 0.95 (clase light)

**Modelo de Forma Facial:**
- Accuracy: ~78% en dataset de test
- Confusión más común: Oval ↔ Round (formas similares)

---

## Referencias

- [TensorFlow Documentation](https://www.tensorflow.org/api_docs)
- [OpenCV Face Module](https://docs.opencv.org/4.x/d7/dbd/group__face.html)
- [MediaPipe Segmentation](https://google.github.io/mediapipe/solutions/selfie_segmentation)
- [Django Best Practices](https://docs.djangoproject.com/en/5.0/)
- [Color Space Conversions](https://en.wikipedia.org/wiki/CIELAB_color_space)

---

**Autor:** Rubén Darío Andrade Contreras
**Fecha:** 2024
**Universidad:** UNEMI - Universidad Estatal de Milagro
