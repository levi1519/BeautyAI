#!/bin/bash

# BeautyAI - Script de Instalación Automática
# Autor: Rubén Darío Andrade Contreras
# Universidad Estatal de Milagro

echo "================================================"
echo "   BeautyAI - Sistema de Recomendaciones ML    "
echo "================================================"
echo ""

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Función para imprimir con colores
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Verificar Python
echo "Verificando requisitos..."
if ! command -v python3 &> /dev/null; then
    print_error "Python 3 no está instalado. Por favor instala Python 3.8 o superior."
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
print_success "Python $PYTHON_VERSION encontrado"

# Verificar pip
if ! command -v pip3 &> /dev/null; then
    print_error "pip3 no está instalado. Por favor instala pip."
    exit 1
fi
print_success "pip3 encontrado"

# Crear entorno virtual
echo ""
echo "Creando entorno virtual..."
if [ -d "venv" ]; then
    print_warning "El directorio venv ya existe. ¿Deseas eliminarlo y crear uno nuevo? (s/n)"
    read -r response
    if [[ "$response" =~ ^([sS])$ ]]; then
        rm -rf venv
        python3 -m venv venv
        print_success "Nuevo entorno virtual creado"
    else
        print_warning "Usando entorno virtual existente"
    fi
else
    python3 -m venv venv
    print_success "Entorno virtual creado"
fi

# Activar entorno virtual
echo ""
echo "Activando entorno virtual..."
source venv/bin/activate
print_success "Entorno virtual activado"

# Actualizar pip
echo ""
echo "Actualizando pip..."
pip install --upgrade pip > /dev/null 2>&1
print_success "pip actualizado"

# Instalar dependencias
echo ""
echo "Instalando dependencias (esto puede tardar varios minutos)..."
print_warning "TensorFlow y OpenCV son paquetes grandes (~2GB). Ten paciencia."
cd beauty-ai/app || exit 1
pip install -r requirements.txt
if [ $? -eq 0 ]; then
    print_success "Todas las dependencias instaladas correctamente"
else
    print_error "Hubo un error al instalar las dependencias"
    exit 1
fi

# Aplicar migraciones
echo ""
echo "Aplicando migraciones de base de datos..."
python manage.py makemigrations
python manage.py migrate
if [ $? -eq 0 ]; then
    print_success "Migraciones aplicadas correctamente"
else
    print_error "Error al aplicar migraciones"
    exit 1
fi

# Crear carpetas necesarias
echo ""
echo "Creando directorios necesarios..."
mkdir -p media
mkdir -p static
print_success "Directorios creados"

# Preguntar si crear superusuario
echo ""
echo "¿Deseas crear un superusuario para el panel de administración? (s/n)"
read -r create_superuser
if [[ "$create_superuser" =~ ^([sS])$ ]]; then
    python manage.py createsuperuser
fi

# Verificar modelos ML
echo ""
echo "Verificando modelos de Machine Learning..."
MODELS_DIR="beautyai/models"
MODELS_FOUND=0

if [ -f "$MODELS_DIR/skintone_model.keras" ]; then
    print_success "Modelo de tono de piel encontrado (396 MB)"
    ((MODELS_FOUND++))
else
    print_warning "Modelo de tono de piel NO encontrado"
fi

if [ -f "$MODELS_DIR/faceshape_model.keras" ]; then
    print_success "Modelo de forma facial encontrado (632 MB)"
    ((MODELS_FOUND++))
else
    print_warning "Modelo de forma facial NO encontrado"
fi

if [ -f "$MODELS_DIR/lbfmodel.yaml" ]; then
    print_success "Modelo de landmarks encontrado (55 MB)"
    ((MODELS_FOUND++))
else
    print_warning "Modelo de landmarks NO encontrado"
fi

if [ -f "$MODELS_DIR/hair_segmenter.tflite" ]; then
    print_success "Modelo de segmentación de cabello encontrado (764 KB)"
    ((MODELS_FOUND++))
else
    print_warning "Modelo de segmentación de cabello NO encontrado"
fi

if [ $MODELS_FOUND -lt 4 ]; then
    print_warning "Algunos modelos no fueron encontrados. Asegúrate de tenerlos en $MODELS_DIR"
fi

# Instrucciones finales
echo ""
echo "================================================"
echo "          ¡INSTALACIÓN COMPLETADA!             "
echo "================================================"
echo ""
echo "Para iniciar el servidor, ejecuta:"
echo ""
echo -e "${GREEN}  cd beauty-ai/app${NC}"
echo -e "${GREEN}  source ../../venv/bin/activate${NC}"
echo -e "${GREEN}  python manage.py runserver${NC}"
echo ""
echo "Luego abre tu navegador en: http://127.0.0.1:8000/"
echo ""
echo "Panel de administración: http://127.0.0.1:8000/admin/"
echo ""
echo "================================================"
echo "   Desarrollado por Rubén Andrade - UNEMI     "
echo "================================================"
