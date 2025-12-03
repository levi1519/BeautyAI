# BeautyAI - Quick Start Guide

Esta guía te permitirá tener BeautyAI funcionando en **menos de 10 minutos**.

---

## Requisitos Mínimos

- **Python:** 3.8 o superior
- **RAM:** 4GB mínimo (8GB recomendado para modelos ML)
- **Espacio en disco:** 3GB (2GB para modelos + 1GB para dependencias)
- **Sistema Operativo:** Linux, macOS, o Windows con WSL

---

## Instalación Rápida (Linux/macOS)

### Opción 1: Script Automático (Recomendado)

```bash
# 1. Clonar el repositorio
git clone https://github.com/tu-usuario/BeautyAI.git
cd BeautyAI/BAI

# 2. Ejecutar script de instalación
chmod +x setup.sh
./setup.sh
```

El script automáticamente:
- Crea entorno virtual
- Instala todas las dependencias
- Aplica migraciones
- Verifica modelos ML

### Opción 2: Instalación Manual

```bash
# 1. Clonar repositorio
git clone https://github.com/tu-usuario/BeautyAI.git
cd BeautyAI/BAI/beauty-ai/app

# 2. Crear entorno virtual
python3 -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate

# 3. Instalar dependencias
pip install -r requirements.txt

# 4. Aplicar migraciones
python manage.py migrate

# 5. (Opcional) Crear superusuario
python manage.py createsuperuser
```

---

## Instalación Rápida (Windows)

```powershell
# 1. Clonar repositorio
git clone https://github.com/tu-usuario/BeautyAI.git
cd BeautyAI\BAI\beauty-ai\app

# 2. Crear entorno virtual
python -m venv venv
venv\Scripts\activate

# 3. Instalar dependencias
pip install -r requirements.txt

# 4. Aplicar migraciones
python manage.py migrate

# 5. (Opcional) Crear superusuario
python manage.py createsuperuser
```

---

## Ejecutar el Servidor

```bash
# Activar entorno virtual (si no está activo)
source venv/bin/activate  # Windows: venv\Scripts\activate

# Iniciar servidor de desarrollo
cd beauty-ai/app
python manage.py runserver
```

**Servidor corriendo en:** http://127.0.0.1:8000/

---

## Primera Prueba (2 minutos)

1. **Accede a la aplicación**
   ```
   http://127.0.0.1:8000/
   ```

2. **Regístrate como nuevo usuario**
   - Haz clic en "Registrarse"
   - Completa el formulario
   - Inicia sesión

3. **Prueba el análisis de tono de piel**
   - Ve a "Reconocimiento de Tono de Piel"
   - Sube una foto de rostro o usa la cámara
   - Haz clic en "Analizar"
   - Observa las recomendaciones de maquillaje

4. **Prueba la recomendación de cejas**
   - Ve a "Recomendación de Cejas"
   - Sube una foto de rostro
   - Observa la forma facial detectada y cejas recomendadas
   - Revisa las imágenes procesadas con landmarks

5. **Prueba el try-on de cabello**
   - Ve a "Recomendación de Cabello"
   - Sube una foto de rostro
   - Observa las recomendaciones de color
   - Selecciona un color y prueba el try-on virtual

---

## Verificación de Modelos

Los modelos ML deben estar en `beauty-ai/app/beautyai/models/`:

```bash
ls -lh beauty-ai/app/beautyai/models/
```

**Deberías ver:**
```
skintone_model.keras       (~396 MB)
faceshape_model.keras      (~632 MB)
lbfmodel.yaml             (~55 MB)
hair_segmenter.tflite     (~764 KB)
```

Si los modelos faltan, el proyecto no funcionará correctamente.

---

## Prueba de API (cURL)

### 1. Crear sesión (Login)

```bash
curl -X POST http://127.0.0.1:8000/login/ \
  -d "username=tu_usuario&password=tu_password" \
  -c cookies.txt
```

### 2. Analizar tono de piel

```bash
curl -X POST http://127.0.0.1:8000/api/recognition/skintone \
  -b cookies.txt \
  -F "image=@/ruta/a/tu/foto.jpg" \
  -H "X-CSRFToken: TU_CSRF_TOKEN"
```

### 3. Recomendación de cejas

```bash
curl -X POST http://127.0.0.1:8000/api/recognition/eyebrow \
  -b cookies.txt \
  -F "image=@/ruta/a/tu/foto.jpg" \
  -H "X-CSRFToken: TU_CSRF_TOKEN"
```

---

## Testing de Modelos

El proyecto incluye scripts de testing:

```bash
# Navegar al directorio de beautyai
cd beauty-ai/app/beautyai

# Test de tono de piel
python beautyTest.py

# Test de forma facial
python faceshapeTest.py

# Test de detección facial
python detectFaceTest.py
```

---

## Solución de Problemas Comunes

### Error: "No module named 'tensorflow'"

**Solución:** El entorno virtual no está activo o TensorFlow no se instaló.

```bash
source venv/bin/activate
pip install tensorflow==2.16.1
```

### Error: "No se detectó ningún rostro"

**Causas posibles:**
- Imagen muy oscura o borrosa
- Rostro muy pequeño en la imagen
- Imagen no contiene un rostro frontal

**Solución:** Usa una imagen con:
- Buena iluminación
- Rostro frontal y visible
- Resolución mínima 640x480

### Error: "Cannot load model"

**Causa:** Los modelos ML no están en la ubicación correcta.

**Solución:** Verifica que los archivos .keras, .yaml y .tflite estén en:
```
beauty-ai/app/beautyai/models/
```

### Servidor lento en primera request

**Causa:** Los modelos ML (>1GB) se cargan en la primera petición.

**Normal:** La primera request puede tomar 5-10 segundos mientras se cargan los modelos. Las siguientes serán rápidas (<3s).

### Error: "SQLite object created in a thread"

**Causa:** Problema conocido con SQLite y desarrollo.

**Solución temporal:** Agrega a `settings.py`:
```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
        'OPTIONS': {
            'timeout': 20,
        }
    }
}
```

---

## Panel de Administración

Accede al panel de Django admin:

```
URL: http://127.0.0.1:8000/admin/
Usuario: [tu superusuario]
Password: [tu password]
```

Desde aquí puedes:
- Gestionar usuarios (Empleado)
- Ver comentarios
- Gestionar imágenes subidas

---

## Siguientes Pasos

### Para Desarrollo

1. **Configurar entorno de desarrollo:**
   ```bash
   pip install django-extensions ipython
   python manage.py shell_plus
   ```

2. **Habilitar debug toolbar:**
   ```bash
   pip install django-debug-toolbar
   # Añadir a INSTALLED_APPS en settings.py
   ```

3. **Ejecutar tests:**
   ```bash
   python manage.py test
   ```

### Para Producción

1. **Cambiar a PostgreSQL:**
   ```python
   # En settings.py
   DATABASES = {
       'default': {
           'ENGINE': 'django.db.backends.postgresql',
           'NAME': 'beautyai_db',
           'USER': 'usuario',
           'PASSWORD': 'password',
           'HOST': 'localhost',
           'PORT': '5432',
       }
   }
   ```

2. **Configurar Gunicorn:**
   ```bash
   pip install gunicorn
   gunicorn app.wsgi:application --bind 0.0.0.0:8000
   ```

3. **Configurar archivos estáticos:**
   ```bash
   python manage.py collectstatic
   ```

4. **Variables de entorno:**
   ```bash
   # Crear .env
   SECRET_KEY=tu_secret_key_seguro
   DEBUG=False
   ALLOWED_HOSTS=tudominio.com
   ```

---

## Estructura de Carpetas

```
BeautyAI/BAI/
├── beauty-ai/
│   └── app/
│       ├── manage.py              ← Comandos Django
│       ├── db.sqlite3            ← Base de datos
│       ├── app/                  ← Configuración Django
│       ├── modulos/              ← App principal
│       ├── beautyai/             ← Módulo ML
│       │   └── models/           ← Modelos pre-entrenados
│       ├── templates/            ← HTML templates
│       ├── static/               ← CSS, JS, imágenes
│       └── media/                ← Archivos de usuario
├── venv/                         ← Entorno virtual
├── README.md                     ← Documentación principal
├── setup.sh                      ← Script de instalación
└── requirements.txt              ← Dependencias Python
```

---

## Recursos Adicionales

- **README Principal:** `README.md` - Documentación completa
- **Detalles Técnicos:** `docs/TECHNICAL_DETAILS.md` - Arquitectura de modelos
- **Para Reclutadores:** `docs/PROJECT_HIGHLIGHTS.md` - Skills demostrados
- **Licencia:** `LICENSE` - MIT License

---

## Comandos Útiles

```bash
# Crear migraciones
python manage.py makemigrations

# Aplicar migraciones
python manage.py migrate

# Crear superusuario
python manage.py createsuperuser

# Ejecutar shell interactivo
python manage.py shell

# Colectar archivos estáticos
python manage.py collectstatic

# Ejecutar tests
python manage.py test

# Ver URLs disponibles
python manage.py show_urls  # Requiere django-extensions
```

---

## Obtener Ayuda

Si encuentras problemas:

1. **Revisa la documentación:** `README.md` y `docs/TECHNICAL_DETAILS.md`
2. **Verifica logs:** Los errores aparecen en la terminal donde corre el servidor
3. **Contacta al desarrollador:**
   - Email: randradec@unemi.edu.ec
   - Teléfono: +593 981049912

---

## Demostración Rápida para Reclutadores

**Tiempo total: 5 minutos**

```bash
# 1. Instalación automática (2 min)
git clone https://github.com/tu-usuario/BeautyAI.git
cd BeautyAI/BAI && ./setup.sh

# 2. Iniciar servidor (30 seg)
cd beauty-ai/app
source ../../venv/bin/activate
python manage.py runserver

# 3. Probar en navegador (2 min)
# - Abrir http://127.0.0.1:8000/
# - Registrarse
# - Probar las 3 funcionalidades

# 4. Revisar código (1 min)
# - Abrir beauty-ai/app/beautyai/prediction.py
# - Revisar arquitectura de modelos
# - Ver API endpoints en modulos/views.py
```

---

**¡Listo para impresionar!**

Desarrollado por **Rubén Darío Andrade Contreras** | Universidad Estatal de Milagro | 2024
