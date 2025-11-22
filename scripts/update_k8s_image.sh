#!/bin/bash
set -e

IMAGE_NAME="$1"
K8S_DEPLOYMENT_FILE="k8s/deployment.yml"
COMMIT_MESSAGE="ci: update image to ${IMAGE_NAME}"

if [ -z "$IMAGE_NAME" ]; then
  echo "❌ Error: Image name is required"
  echo "Usage: $0 <image_name>"
  exit 1
fi

echo "🔄 Updating Kubernetes deployment image..."
echo "New image: $IMAGE_NAME"

# Настраиваем Git
git config --global user.name "github-actions[bot]"
git config --global user.email "github-actions[bot]@users.noreply.github.com"

# Создаем backup файла
cp "$K8S_DEPLOYMENT_FILE" "${K8S_DEPLOYMENT_FILE}.backup"

# Обновляем image в deployment.yml
if sed -i "s|image:.*|image: ${IMAGE_NAME}|g" "$K8S_DEPLOYMENT_FILE"; then
  echo "✅ Successfully updated deployment.yml"
else
  echo "❌ Failed to update deployment.yml"
  exit 1
fi

# Показываем изменения
echo "📋 Changes made:"
git diff "$K8S_DEPLOYMENT_FILE" || true

# Добавляем файл в git
git add "$K8S_DEPLOYMENT_FILE"

# Проверяем есть ли изменения для коммита
if git diff --staged --quiet; then
  echo "ℹ️  No changes to commit."
  # Восстанавливаем оригинальный файл
  mv "${K8S_DEPLOYMENT_FILE}.backup" "$K8S_DEPLOYMENT_FILE"
else
  echo "💾 Committing changes..."
  git commit -m "$COMMIT_MESSAGE"
  echo "✅ Changes committed successfully: $COMMIT_MESSAGE"
fi

# Удаляем backup файл
rm -f "${K8S_DEPLOYMENT_FILE}.backup"

echo "🎉 Kubernetes deployment update completed!"
