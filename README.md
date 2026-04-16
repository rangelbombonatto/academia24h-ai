# Academia 24h — Projeto de teste criado por IA

Este repositório é um projeto de teste criado por IA, com backend em FastAPI e frontend em Flutter. O objetivo é demonstrar um fluxo completo de login, agenda de atividades e administração de usuários em um app de academia 24h.

> Qualquer pessoa pode instalar e executar este projeto seguindo as instruções abaixo.

## Estrutura do projeto

- `backend/` — API FastAPI com autenticação e dados em memória.
- `frontend/` — App Flutter que consome a API e apresenta login, atividades, agendamentos e painel de administração.

## Pré-requisitos

- Git instalado
- Python 3.10+ instalado
- Flutter SDK instalado e configurado no PATH
- Um terminal PowerShell no Windows

## Como usar localmente

### 1. Abrir o projeto

No PowerShell, navegue até a pasta raiz do projeto:

```powershell
cd c:\projects\academia24h-AI
```

### 2. Configurar o backend

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app:app --reload --host 0.0.0.0 --port 8000
```

A API ficará disponível em `http://localhost:8000`.

### 3. Configurar o frontend

Abra outro terminal e execute:

```powershell
cd c:\projects\academia24h-AI\frontend
flutter pub get
flutter run -d windows
```

Para executar no navegador:

```powershell
flutter run -d chrome
```

Se precisar conectar em um emulador Android, use:

```powershell
flutter run -d <device-id>
```

### 4. Testar o sistema

- Abra `http://localhost:8000/docs` para testar a API.
- Usuários de teste:
  - `carlos@example.com` / `senha123`
  - `mariana@example.com` / `senha123`
- Administrador:
  - `admin@example.com` / `senha123`

## Como publicar no GitHub

### Se ainda não houver repositório Git local

```powershell
git init
```

### Commitar o projeto

```powershell
git add .
git commit -m "Projeto de teste Academia 24h criado por IA"
```

### Publicar usando GitHub CLI

Se você tiver o GitHub CLI instalado e configurado:

```powershell
gh repo create academia24h-ai --public --source=. --remote=origin --push
```

### Publicar usando o GitHub Web

1. Crie um novo repositório no GitHub com o nome desejado.
2. Copie o comando mostrado pelo GitHub para conectar o remoto.
3. No terminal, adicione o remoto e envie o código:

```powershell
git remote add origin https://github.com/<seu-usuario>/<nome-do-repo>.git
git push -u origin main
```

## Observações importantes

- Este é um projeto de teste criado por IA.
- O backend usa armazenamento em memória; ao reiniciar o servidor, todos os dados temporários são perdidos.
- As instruções acima permitem que qualquer pessoa instale e execute o projeto localmente.

## Estrutura resumida

- `backend/app.py` — servidor FastAPI.
- `frontend/lib/main.dart` — app Flutter.

## Dicas finais

- Se o frontend não conseguir acessar a API, confirme que o backend está rodando em `http://localhost:8000`.
- Use a documentação `http://localhost:8000/docs` para testar endpoints e login.
