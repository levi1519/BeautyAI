# BeautyAI - Sistema Inteligente de Recomendaciones de Belleza

<div align="center">

![Python](https://img.shields.io/badge/Python-3.x-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Django](https://img.shields.io/badge/Django-5.0.6-092E20?style=for-the-badge&logo=django&logoColor=white)
![TensorFlow](https://img.shields.io/badge/TensorFlow-2.16.1-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)
![OpenCV](https://img.shields.io/badge/OpenCV-4.10.0-5C3EE8?style=for-the-badge&logo=opencv&logoColor=white)
![MediaPipe](https://img.shields.io/badge/MediaPipe-0.10.14-0097A7?style=for-the-badge&logo=google&logoColor=white)

**Plataforma web de análisis facial con Machine Learning para recomendaciones personalizadas de belleza**

[Características](#características) • [Tecnologías](#tecnologías) • [Arquitectura](#arquitectura) • [Instalación](#instalación) • [API](#documentación-api) • [Contacto](#contacto)

</div>

---

## Sobre el Proyecto

BeautyAI es una aplicación web full-stack que integra múltiples modelos de Deep Learning para proporcionar recomendaciones de belleza personalizadas basadas en análisis facial automatizado. El sistema utiliza redes neuronales convolucionales, detección de landmarks faciales y segmentación semántica para ofrecer tres funcionalidades principales:

- **Recomendación de Estilo de Cejas** según la forma del rostro
- **Recomendación de Tonos de Cabello** según el tono y subtono de piel
- **Reconocimiento de Tono de Piel** para bases de maquillaje

### Motivación

Este proyecto nace como parte de mi formación académica en Ingeniería de Software en la Universidad Estatal de Milagro, con el objetivo de aplicar conocimientos de Computer Vision, Machine Learning y Desarrollo Web en un caso de uso real que combine tecnología con la industria de la belleza.

---

## Características Principales

### 1. Análisis de Forma Facial y Recomendación de Cejas

- Detección automática de rostros usando Haar Cascades de OpenCV
- Extracción de 68 landmarks faciales con modelo LBF (Local Binary Features)
- Clasificación de forma de rostro en 5 categorías usando CNN:
  - Corazón (Heart)
  - Alargado (Oblong)
  - Ovalado (Oval)
  - Redondo (Round)
  - Cuadrado (Square)
- Recomendaciones de estilos de cejas (redondeadas, arqueadas, rectas) según morfología facial
- Visualización de landmarks y resultados procesados

### 2. Análisis de Tono de Piel y Recomendación de Cabello

- Clasificación de tono de piel (claro/moreno) mediante Red Neuronal Densa
- Detección de subtono (cálido/neutral/frío) por análisis HSV en región de interés
- Base de datos extensa con 100+ recomendaciones de tonos de cabello:
  - Nombres comerciales y técnicos
  - Códigos ICC (International Color Chart)
  - Códigos hexadecimales
  - Referencias de marcas (L'Oréal, Garnier, Schwarzkopf, etc.)
- **Prueba Virtual de Color de Cabello** con MediaPipe:
  - Segmentación semántica de cabello
  - Aplicación de color en espacio LAB para realismo
  - Preservación de luminosidad y textura

### 3. Reconocimiento de Tono de Piel para Maquillaje

- Análisis facial completo (tono + subtono)
- Recomendaciones de bases de maquillaje especializadas:
  - Marcas premium (Fenty Beauty, MAC, NARS, Charlotte Tilbury)
  - Tonos específicos con códigos de referencia
  - Paleta de colores en hexadecimal
- Interfaz intuitiva para captura de imagen (cámara/archivo)

### Características Técnicas

- Sistema de autenticación completo (registro, login, logout)
- Gestión de perfiles de usuario con fotos
- Sistema de almacenamiento de imágenes organizado por usuario
- API RESTful con endpoints documentados
- Manejo robusto de errores y validaciones
- Interfaz responsive en español
- Sistema de comentarios y valoraciones

---

## Tecnologías

### Backend

| Tecnología | Versión | Uso |
|-----------|---------|-----|
| **Django** | 5.0.6 | Framework web principal |
| **TensorFlow** | 2.16.1 | Framework de Deep Learning |
| **Keras** | 3.3.3 | API de alto nivel para redes neuronales |
| **OpenCV** | 4.10.0 | Computer Vision (detección facial, landmarks) |
| **MediaPipe** | 0.10.14 | Segmentación de cabello |
| **NumPy** | 1.26.4 | Procesamiento numérico |
| **Pillow** | 10.3.0 | Manipulación de imágenes |
| **SQLite** | 3 | Base de datos |

### Frontend

- **JavaScript ES6** (Vanilla)
- **jQuery** 1.11.3
- **SweetAlert2** (Notificaciones)
- **HystModal** (Modales)
- **Font Awesome** 4.5.0
- **CSS3** (Diseño responsive)

### Modelos de Machine Learning

| Modelo | Tamaño | Arquitectura | Clases |
|--------|--------|--------------|--------|
| `skintone_model.keras` | 396 MB | Dense NN (50→50→2) | 2 (claro/moreno) |
| `faceshape_model.keras` | 632 MB | CNN (Conv2D×3 + Dense) | 5 (formas faciales) |
| `hair_segmenter.tflite` | 764 KB | MediaPipe Segmentation | Segmentación binaria |
| `lbfmodel.yaml` | 55 MB | OpenCV LBF | 68 landmarks faciales |

**Total de modelos:** >1 GB de modelos pre-entrenados

---

## Arquitectura del Sistema

```
BeautyAI/
│
├── app/                          # Directorio principal de Django
│   ├── app/                      # Configuración del proyecto
│   │   ├── settings.py           # Configuración de Django
│   │   ├── urls.py               # Enrutamiento principal
│   │   └── wsgi.py               # Configuración WSGI
│   │
│   ├── modulos/                  # Aplicación Django principal
│   │   ├── models.py             # Modelos (Empleado, Comment, ImageAnalysis)
│   │   ├── views.py              # Vistas y lógica de endpoints
│   │   ├── urls.py               # Rutas de la aplicación
│   │   └── forms.py              # Formularios de Django
│   │
│   ├── beautyai/                 # Módulo de Machine Learning
│   │   ├── prediction.py         # Lógica de predicción (CNN, landmarks)
│   │   ├── hairSegmentation.py   # Segmentación y coloración de cabello
│   │   ├── constants.py          # Base de datos de recomendaciones
│   │   ├── datasetProcessor.py   # Preprocesamiento de datasets
│   │   └── models/               # Modelos pre-entrenados (.keras, .tflite)
│   │
│   ├── templates/                # Templates HTML
│   │   ├── index.html            # Dashboard
│   │   ├── rec_tono_piel.html    # Interfaz de tono de piel
│   │   ├── rec_tip_ceja.html     # Interfaz de cejas
│   │   └── rec_tono_cabello.html # Interfaz de cabello
│   │
│   ├── static/                   # Archivos estáticos
│   │   ├── css/                  # Estilos CSS
│   │   ├── js/                   # JavaScript modular
│   │   │   ├── services/         # Capa de servicios API
│   │   │   └── pages/            # Lógica por página
│   │   └── img/                  # Imágenes y recursos
│   │
│   ├── media/                    # Archivos de usuario
│   │   └── user_{id}/            # Carpeta por usuario
│   │       ├── uploaded_image.jpg
│   │       ├── face_rect.jpg
│   │       ├── face_crop.jpg
│   │       ├── face_landmarks.jpg
│   │       └── recolor_hair.jpg
│   │
│   ├── manage.py                 # CLI de Django
│   └── db.sqlite3                # Base de datos SQLite
│
└── requirements.txt              # Dependencias Python (66 paquetes)
```

### Flujo de Datos

```
Usuario → Frontend (JS) → API REST (Django Views) →
→ Módulo ML (beautyai/) → Modelos TF/Keras/OpenCV →
→ Procesamiento → Respuesta JSON → Frontend → UI
```

---

## Instalación y Configuración

### Requisitos Previos

- Python 3.8+
- pip (gestor de paquetes)
- Virtualenv (recomendado)
- 2GB+ de espacio en disco (modelos ML)

### Instalación Paso a Paso

1. **Clonar el repositorio**

```bash
git clone https://github.com/tu-usuario/BeautyAI.git
cd BeautyAI/BAI/beauty-ai/app
```

2. **Crear entorno virtual**

```bash
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
```

3. **Instalar dependencias**

```bash
pip install -r requirements.txt
```

> **Nota:** La instalación de TensorFlow y OpenCV puede tardar varios minutos dependiendo de tu conexión.

4. **Aplicar migraciones**

```bash
python manage.py makemigrations
python manage.py migrate
```

5. **Crear superusuario (opcional)**

```bash
python manage.py createsuperuser
```

6. **Ejecutar servidor de desarrollo**

```bash
python manage.py runserver
```

7. **Acceder a la aplicación**

Abre tu navegador en `http://127.0.0.1:8000/`

---

## Documentación API

### Autenticación

Todos los endpoints de la API requieren autenticación mediante sesión de Django.

### Endpoints Principales

#### 1. Análisis de Tono de Piel

**Endpoint:** `POST /api/recognition/skintone`

**Headers:**
```
Content-Type: multipart/form-data
X-CSRFToken: {token}
```

**Body:**
```json
{
  "image": <archivo>
}
```

**Respuesta:**
```json
{
  "skinTone": "claro",
  "skinSubtone": "cálido",
  "recommendedMakeup": {
    "bases": [
      "Base Fenty Beauty Pro Filt'r Mate Suave (Tono 150)",
      "Base MAC Studio Fix Fluid (Tono NC20)"
    ],
    "colors": ["#F4D7C8", "#ECC9B5", "#E3BFA7"]
  },
  "fileRectUrl": "/media/user_1/face_rect.jpg",
  "fileRectCrop": "/media/user_1/face_crop.jpg"
}
```

#### 2. Recomendación de Cejas

**Endpoint:** `POST /api/recognition/eyebrow`

**Respuesta:**
```json
{
  "faceShape": "oval",
  "recommendedEyebrow": [
    {
      "name": "redondeada",
      "image": "/static/img/rounded_eyebrow.svg"
    },
    {
      "name": "arqueada",
      "image": "/static/img/arqued_eyebrow.svg"
    }
  ],
  "fileRectUrl": "/media/user_1/face_rect.jpg",
  "fileRectCropUrl": "/media/user_1/face_crop.jpg",
  "fileLandmarksUrl": "/media/user_1/face_landmarks.jpg"
}
```

#### 3. Recomendación de Cabello

**Endpoint:** `POST /api/recognition/hairtone`

**Respuesta:**
```json
{
  "skinTone": "claro",
  "skinSubtone": "cálido",
  "recommendedHairTones": [
    {
      "commonName": "Rubio dorado",
      "technicalName": "Nivel 8 Dorado",
      "iccCode": "8.3",
      "hexadecimal": "#F1C27D",
      "brands": {
        "L'Oréal": "Rubio Dorado 83",
        "Garnier": "Nutrisse 83 Rubio Dorado Claro"
      }
    }
  ]
}
```

#### 4. Aplicar Color de Cabello Virtual

**Endpoint:** `POST /api/makeup/hairtone`

**Body:**
```json
{
  "hexadecimal": "#F1C27D"
}
```

**Respuesta:**
```json
{
  "recolorHairUrl": "/media/user_1/recolor_hair.jpg"
}
```

### Manejo de Errores

Todos los endpoints retornan errores en formato:

```json
{
  "error": "Descripción del error",
  "details": "Detalles técnicos (modo debug)"
}
```

**Códigos de estado:**
- `200` - Éxito
- `400` - Error de validación
- `401` - No autenticado
- `500` - Error del servidor

---

## Casos de Uso

### Ejemplo 1: Consultoría de Imagen Virtual

Una usuaria sube su foto y recibe:
- Forma de rostro: **Oval**
- Cejas recomendadas: **Arqueadas o redondeadas**
- Tono de piel: **Claro, subtono cálido**
- Colores de cabello ideales: **Rubios dorados, castaños miel**
- Bases de maquillaje: **Fenty 150, MAC NC20**

### Ejemplo 2: Estilista Profesional

Un estilista usa la plataforma para:
- Analizar clientes rápidamente
- Mostrar visualizaciones profesionales con landmarks
- Probar colores de cabello virtualmente antes de aplicar
- Justificar recomendaciones con datos técnicos (códigos ICC)

---

## Desafíos Técnicos Resueltos

### 1. Precisión en Detección de Subtono

**Problema:** Los tonos de piel tienen variaciones sutiles que afectan recomendaciones.

**Solución:** Implementé análisis HSV en región específica de la mejilla (no todo el rostro) usando landmarks faciales para obtener lecturas más precisas. Los umbrales se calibraron experimentalmente:

```python
# Para piel clara
if mean_hue < 5.21:
    subtone = "cálido"
elif mean_hue < 10.34:
    subtone = "neutral"
else:
    subtone = "frío"
```

### 2. Realismo en Coloración Virtual de Cabello

**Problema:** Cambiar RGB directamente produce resultados artificiales.

**Solución:** Conversión a espacio de color LAB, preservando luminosidad (canal L) y modificando solo canales A y B. Esto mantiene volumen y textura:

```python
img_lab = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2LAB)
l_channel, a_channel, b_channel = cv2.split(img_lab)
# Modificar solo a y b, preservar l
```

### 3. Rendimiento con Modelos Grandes

**Problema:** Modelos de 600MB+ ralentizan respuestas.

**Solución:**
- Carga única de modelos al iniciar Django (no por request)
- Uso de TensorFlow Lite para hair segmentation (764KB vs 50MB+)
- Preprocesamiento eficiente con NumPy vectorizado

### 4. Gestión de Archivos Multiusuario

**Problema:** Conflictos al guardar imágenes procesadas.

**Solución:** Sistema de carpetas por usuario (`media/user_{id}/`) con nombres estandarizados y limpieza automática en cada nueva predicción.

---

## Métricas del Proyecto

- **Líneas de código:** ~5,000+ (Python + JavaScript)
- **Modelos ML:** 4 modelos pre-entrenados (>1GB)
- **Endpoints API:** 8 endpoints REST
- **Base de datos de recomendaciones:** 100+ productos de belleza
- **Tiempo de respuesta promedio:** <3 segundos por análisis
- **Formatos de imagen soportados:** JPG, PNG
- **Dependencias:** 66 paquetes Python

---

## Roadmap Futuro

- [ ] Integración de modelo de reconocimiento de edad
- [ ] Recomendaciones de maquillaje completo (ojos, labios)
- [ ] API pública con autenticación por tokens
- [ ] Aplicación móvil (React Native)
- [ ] Análisis de textura de piel (acné, arrugas)
- [ ] Integración con e-commerce de productos de belleza
- [ ] Soporte multilenguaje (inglés, portugués)
- [ ] Dashboard analytics para estilistas profesionales

---

## Lecciones Aprendidas

Este proyecto me permitió desarrollar habilidades en:

- **Integración de ML en producción:** Optimización de modelos para web
- **Computer Vision:** Detección facial, landmarks, segmentación semántica
- **Arquitectura full-stack:** Separación de capas (API, lógica, UI)
- **Gestión de estado:** Manejo de archivos multiusuario
- **UX/UI:** Diseño de interfaces intuitivas para usuarios no técnicos
- **Investigación aplicada:** Calibración de umbrales y parámetros experimentalmente

---

## Capturas de Pantalla

### Dashboard Principal
![Dashboard](docs/screenshots/dashboard.png)

### Análisis de Forma Facial
![Face Analysis](docs/screenshots/face-analysis.png)

### Prueba Virtual de Color de Cabello
![Hair Try-On](docs/screenshots/hair-tryon.png)

> **Nota:** Las capturas se encuentran en la carpeta `docs/screenshots/` (agregar según disponibilidad)

---

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

---

## Contacto

**Rubén Darío Andrade Contreras**
*Estudiante de Ingeniería de Software - Universidad Estatal de Milagro*

- **Ubicación:** Milagro, Guayas, Ecuador
- **Email Profesional:** randradec@unemi.edu.ec | rubenandrade@uees.edu.ec
- **Teléfono:** +593 981049912
- **Idiomas:** Español (nativo), Inglés (B2)
- **Semestre Actual:** Octavo Semestre - Ingeniería de Software

### Disponibilidad

Actualmente abierto a oportunidades de:
- Desarrollo Full-Stack (Python/Django)
- Machine Learning Engineering
- Computer Vision
- Posiciones remotas en LATAM

---

## Agradecimientos

- **Universidad Estatal de Milagro (UNEMI)** por la formación académica
- **Comunidad de TensorFlow** por la documentación y recursos
- **OpenCV Community** por las herramientas de Computer Vision
- **Google MediaPipe** por el modelo de segmentación

---

<div align="center">

**⭐ Si este proyecto te resultó útil, considera darle una estrella en GitHub ⭐**

Desarrollado con dedicación por [Rubén Andrade](https://github.com/tu-usuario) | 2024

</div>
