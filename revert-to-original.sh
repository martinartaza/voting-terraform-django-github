#!/bin/bash

# Script para revertir al proyecto original
echo "🔄 Revertiendo al proyecto original..."

# Ir al directorio padre
cd ..

# Remover el proyecto GitHub
echo "🗑️  Removiendo proyecto GitHub..."
rm -rf voting-terraform-django-github/

# Restaurar cloudbuild.yaml original
echo "📝 Restaurando cloudbuild.yaml original..."
git checkout -- cloudbuild.yaml

# Remover del .gitignore
echo "📝 Actualizando .gitignore..."
sed -i '' '/voting-terraform-django-github\//d' .gitignore

# Aplicar Terraform
echo "🚀 Aplicando Terraform..."
terraform apply -auto-approve

echo "✅ Reversión completada!"
echo "🌐 El sitio está funcionando en: $(terraform output cloud_run_url)" 