# Устанавливаем переменную PWD для устранения предупреждения
$Env:PWD = "D:\Projects\OpenDevin"

# Переходим в папку frontend
Write-Host "Synchronizing dependencies in frontend..."
cd frontend
Remove-Item -Recurse -Force node_modules -ErrorAction SilentlyContinue
Remove-Item -Force package-lock.json -ErrorAction SilentlyContinue
npm install
cd ..

# Очищаем старые образы
Write-Host "Cleaning up old Docker images..."
docker compose down
docker builder prune -f

# Пересобираем проект
Write-Host "Building and starting OpenDevin..."
docker compose up --build